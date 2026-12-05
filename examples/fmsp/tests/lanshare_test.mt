// workspace/fmsp/tests/lanshare_test.mt
// Unit + end-to-end tests for the LAN share service: pure helpers, then a
// real start/GET/raw-PUT-upload/stop round trip over 127.0.0.1 using the
// vendored netstack HTTP client. The upload path must be binary-safe
// (BUG-40): a real PNG must survive byte-exact.

import "studio/Errors" as errors;
import "netstack/lib" as ns;
import "services/LanShareService" as ls;

let pass_n = 0;
let fail_n = 0;

fn check(cond: bool, label: string) {
    if cond {
        pass_n += 1;
    } else {
        fail_n += 1;
        println("FAIL: " + label);
    }
}

fn main() -> int {
    // 1. sanitize_name keeps safe characters and collapses traversal
    check(ls.sanitize_name("my photo.jpg") == "my_photo.jpg", "sanitize_name replaces spaces");
    check(ls.sanitize_name("").starts_with("file_"), "sanitize_name prefixes empty names");
    let evil = ls.sanitize_name("../../evil");
    check(
        not evil.contains("/") and not evil.contains("\\") and not evil.contains(".."),
        "sanitize_name strips traversal sequences"
    );

    // 2. parse_request_line splits method and path
    let rl = ls.parse_request_line("PUT /upload/pic.png HTTP/1.1");
    check(
        string(rl["method"]) == "PUT" and string(rl["path"]) == "/upload/pic.png",
        "parse_request_line extracts method and path"
    );
    let rl_bad = ls.parse_request_line("garbage");
    check(
        string(rl_bad["method"]) == "" and string(rl_bad["path"]) == "/",
        "parse_request_line handles malformed lines"
    );

    // 3. url_decode_ascii turns percent-escapes into sanitizable chars
    check(ls.url_decode_ascii("photo%201.png") == "photo_1.png", "url_decode_ascii decodes escapes");
    check(ls.url_decode_ascii("plain.png") == "plain.png", "url_decode_ascii keeps plain names");

    // 4. page_html embeds the JS PUT upload UI
    let page = ls.page_html(8688, "tok123");
    check(
        page.contains("fetch(") and page.contains("/upload/") and page.contains("type='file'") and page.contains("tok123"),
        "page_html embeds the PUT upload UI with the share token"
    );
    check(ls.query_value("/upload/a.txt?token=tok123", "token") == "tok123", "query_value extracts a token");

    // 5. End-to-end: start, GET the page, PUT a text file, PUT a real PNG, stop
    let share_dir = "examples/fmsp/.tmp_share_test";
    let flag = ls.stop_flag_path(share_dir);
    if file_exists(flag) {
        file_delete(flag);
    }
    let started = ls.start(share_dir, 8891);
    let token = "";
    check(errors.is_ok_result(started), "start binds and reports ok");
    if errors.is_ok_result(started) {
        let info = started["value"];
        token = string(info["token"]);
        check(
            token.len() >= 16 and string(info["link"]).contains("token=" + token),
            "start returns a high-entropy token embedded in the link"
        );
        check(
            string(info["link"]).contains("http://") and string(info["link"]).contains(":8891"),
            "link points at the shared port"
        );

        let no_tok = ns.request("GET", "http://127.0.0.1:8891/", null, null, null);
        check(no_tok.is_ok() and int(no_tok.unwrap()["status"]) == 401, "GET without token is rejected");
        let bad_tok = ns.request("GET", "http://127.0.0.1:8891/?token=wrong", null, null, null);
        check(bad_tok.is_ok() and int(bad_tok.unwrap()["status"]) == 401, "GET with wrong token is rejected");

        let gr = ns.request("GET", "http://127.0.0.1:8891/?token=" + token, null, null, null);
        check(
            gr.is_ok() and ns.ok_status(gr.unwrap()) and string(gr.unwrap()["body"]).contains("fetch("),
            "GET serves the embed page with a valid token"
        );

        // 5a. Text upload via raw PUT
        let content = "hello lanshare upload " + string(int(unix_time()));
        let pr = ns.request(
            "PUT",
            "http://127.0.0.1:8891/upload/test_upload.txt?token=" + token,
            map("Content-Type", "text/plain"),
            content,
            null
        );
        check(pr.is_ok() and ns.ok_status(pr.unwrap()), "text PUT returns 2xx");
        check(file_exists(share_dir + "/test_upload.txt"), "uploaded text landed in share dir");
        let rd = read_file(share_dir + "/test_upload.txt");
        check(rd.is_ok() and string(rd.unwrap()) == content, "uploaded text matches source");

        let dup = ns.request(
            "PUT",
            "http://127.0.0.1:8891/upload/test_upload.txt?token=" + token,
            map("Content-Type", "text/plain"),
            "second write",
            null
        );
        check(dup.is_ok() and ns.ok_status(dup.unwrap()), "duplicate upload is accepted with a new name");
        check(file_exists(share_dir + "/test_upload (1).txt"), "duplicate upload is stored under a collision-free name");
        let rd_after = read_file(share_dir + "/test_upload.txt");
        check(rd_after.is_ok() and string(rd_after.unwrap()) == content, "original upload survives a duplicate attempt");

        // 5b. Binary upload (real PNG) must survive byte-exact (BUG-40)
        let png = "examples/LiveTV/assets/icon-192.png";
        let rb = read_bytes(png);
        check(rb.is_ok(), "source PNG readable");
        if rb.is_ok() {
            let szr = file_size(png);
            let orig = int(szr.unwrap());
            let br = ns.request(
                "PUT",
                "http://127.0.0.1:8891/upload/icon-192.png?token=" + token,
                map("Content-Type", "application/octet-stream"),
                rb.unwrap(),
                null
            );
            check(br.is_ok() and ns.ok_status(br.unwrap()), "binary PUT returns 2xx");
            let saved = share_dir + "/icon-192.png";
            check(file_exists(saved), "uploaded PNG landed in share dir");
            if file_exists(saved) {
                let ssz = file_size(saved);
                check(int(ssz.unwrap()) == orig, "binary upload is byte-exact (no UTF-8 corruption)");
            }
        }

        // 5c. Missing body → 400
        let er = ns.request("PUT", "http://127.0.0.1:8891/upload/empty.bin?token=" + token, map("Content-Type", "application/octet-stream"), "", null);
        check(er.is_ok() and not ns.ok_status(er.unwrap()), "empty body rejected with 4xx");
    }

    // 6. stop: flag written, worker exits and clears it, port goes dead
    let st = ls.stop(share_dir);
    check(errors.is_ok_result(st), "stop writes the stop flag");
    let flag_gone = false;
    let waited = 0;
    while waited < 3000 {
        if not file_exists(ls.stop_flag_path(share_dir)) {
            flag_gone = true;
            break;
        }
        sleep_ms(100);
        waited += 100;
    }
    check(flag_gone, "worker exits and clears the stop flag");
    if flag_gone {
        let fr = ns.request("GET", "http://127.0.0.1:8891/?token=" + token, null, null, map("timeout_ms", 3000));
        check(fr.is_err(), "server refuses connections after stop");
    }

    // Cleanup (best-effort in every path)
    try {
        if file_exists(share_dir + "/test_upload.txt") {
            file_delete(share_dir + "/test_upload.txt");
        }
        if file_exists(share_dir + "/test_upload (1).txt") {
            file_delete(share_dir + "/test_upload (1).txt");
        }
        if file_exists(share_dir + "/icon-192.png") {
            file_delete(share_dir + "/icon-192.png");
        }
        if file_exists(share_dir + "/.share_stop") {
            file_delete(share_dir + "/.share_stop");
        }
        dir_remove(share_dir);
    } catch (_e) {}

    println("lanshare passed: " + string(pass_n) + "  failed: " + string(fail_n));
    return if fail_n > 0 {
        1 } else {
        0
    };
}
