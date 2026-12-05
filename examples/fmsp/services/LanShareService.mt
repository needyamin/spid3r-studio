// workspace/fmsp/services/LanShareService.mt
// One-click LAN sharing: an embedded HTTP upload server built on the vendored
// netstack transport. Any device on the same Wi-Fi opens the share link in a
// browser and drops files straight into the shared folder.
//
// Concurrency model: start() binds a TCP listener and spawns one worker fiber
// (spawn()). The worker polls accept_timeout(250ms) so it can also watch a
// stop-flag file between accepts. Each connection serves exactly one request
// inside try/catch, and the connection is closed on every path.
//
// Binary safety (BUG-40): multipart bodies must NEVER pass through Spid3r
// strings — string(bytes) UTF-8-decodes and destroys binary data. Uploads
// therefore use a JS-driven "PUT /upload/<name>" with the raw file body; the
// server reads the request head one byte at a time (so no body bytes ever
// enter the text rbuf) and saves the body with native write_bytes, exactly
// like netstack's own download path.
//
// Import policy (ARCH): netstack modules + studio/Errors only.

import "studio/Errors" as errors;
import "netstack/lib" as ns;

const CONN_TIMEOUT_MS: int = 10000;
const ACCEPT_WAIT_MS: int = 250;
const MAX_PORT_PROBES: int = 10;
const MAX_HEAD_BYTES: int = 16384;
const MAX_UPLOAD_BYTES: int = 67108864;
const REQUEST_DEADLINE_MS: int = 30000;
const STOP_WAIT_MS: int = 3000;

// ---------------------------------------------------------------------------
// Pure helpers (exported for tests)
// ---------------------------------------------------------------------------

/// Keep [A-Za-z0-9._-]; every other character becomes "_". Dot runs collapse
/// so the result can never contain ".." or a path separator.
public fn sanitize_name(name: string) -> string {
    let allowed = "abcdefghijklmnopqrstuvwxyz0123456789._-";
    let src = string(name).trim();
    let out = "";
    let prev_dot = false;
    let i = 0;
    while i < len(src) {
        let ch = src.slice(i, i + 1);
        let lo = ch.lower();
        if allowed.contains(lo) {
            if ch == "." and prev_dot {
                out = out + "_";
            } else {
                out = out + ch;
            }
            prev_dot = ch == ".";
        } else {
            out = out + "_";
            prev_dot = false;
        }
        i += 1;
    }
    if len(out) == 0 {
        return "file_upload";
    }
    return out;
}

/// Parse "METHOD /path HTTP/1.1" into {method, path}. Malformed lines yield
/// an empty method and "/" so callers can 404 safely.
public fn parse_request_line(line: string) -> map {
    let t = string(line).trim();
    let raw = t.split(" ");
    let parts = [];
    for p in raw {
        let s = string(p).trim();
        if len(s) > 0 {
            parts.push(s);
        }
    }
    if len(parts) < 2 {
        return map("method", "", "path", "/");
    }
    return map("method", string(parts[0]), "path", string(parts[1]));
}

/// Decode the ASCII percent-escapes a browser produces. Only %XX sequences
/// are touched and every decoded non-allowed character is sanitized to "_"
/// by sanitize_name afterwards, so replacing any escape with "_" is safe.
public fn url_decode_ascii(s: string) -> string {
    let src = string(s);
    let out = "";
    let i = 0;
    while i < len(src) {
        let ch = src.slice(i, i + 1);
        if ch == "%" and i + 2 < len(src) {
            let h1 = src.slice(i + 1, i + 2);
            let h2 = src.slice(i + 2, i + 3);
            if is_hex_digit(h1) and is_hex_digit(h2) {
                out = out + "_";
                i += 3;
                continue;
            }
        }
        out = out + ch;
        i += 1;
    }
    return out;
}

fn is_hex_digit(ch: string) -> bool {
    let c = string(ch).upper();
    let digits = "0123456789ABCDEF";
    return digits.contains(c) and len(c) == 1;
}

fn last_index_of(s: string, needle: string) -> int {
    let from = s.len() - needle.len();
    while from >= 0 {
        if s.slice(from, from + needle.len()) == needle {
            return from;
        }
        from -= 1;
    }
    return -1;
}

/// Extract one ASCII query parameter without decoding (tokens are hex).
public fn query_value(path: string, key: string) -> string {
    let q = path.index_of("?");
    if q < 0 {
        return "";
    }
    let rest = path.slice(q + 1, len(path));
    for pair in rest.split("&") {
        let eq = string(pair).index_of("=");
        if eq <= 0 {
            continue;
        }
        if string(pair).slice(0, eq) == key {
            return string(pair).slice(eq + 1, len(string(pair)));
        }
    }
    return "";
}

fn decode_upload_path(path: string) -> string {
    let q = path.index_of("?");
    if q < 0 {
        return path;
    }
    return path.slice(0, q);
}

/// Pick a non-destructive destination. Returns "" when all candidates exist.
fn unique_upload_path(share_dir: string, name: string) -> string {
    if not file_exists(share_dir + "/" + name) and not is_dir(share_dir + "/" + name) {
        return share_dir + "/" + name;
    }
    let dot = last_index_of(name, ".");
    let stem = name;
    let ext = "";
    if dot > 0 {
        stem = name.slice(0, dot);
        ext = name.slice(dot, len(name));
    }
    let i = 1;
    while i < 100 {
        let candidate = share_dir + "/" + stem + " (" + string(i) + ")" + ext;
        if not file_exists(candidate) and not is_dir(candidate) {
            return candidate;
        }
        i += 1;
    }
    return "";
}

fn make_share_token() -> string {
    try {
        let rb = random_bytes(18);
        if rb.is_ok() {
            return string(rb.unwrap().to_hex());
        }
    } catch (_e) {}
    return "";
}

/// The upload page served at "/". Dark theme, no external assets; uploads use
/// fetch PUT so file bodies travel as raw bytes (never multipart text).
public fn page_html(port: int, token: string = "") -> string {
    let safe_token = string(token).replace("'", "%27").replace("\"", "%22");
    let html = "<!DOCTYPE html>"
        + "<html><head><meta charset='utf-8'>"
        + "<meta name='viewport' content='width=device-width, initial-scale=1'>"
        + "<title>FMSP Share</title><style>"
        + "body{background:#0b0f1a;color:#e6e9f2;font-family:system-ui,sans-serif;"
        + "margin:0;min-height:100vh;display:flex;align-items:center;justify-content:center}"
        + ".card{background:#121a2e;border:1px solid #1f2b47;border-radius:12px;"
        + "padding:32px;max-width:420px;width:90%;text-align:center}"
        + "h1{margin:0 0 8px;font-size:22px;color:#ffffff}"
        + "p{color:#8b93a7;font-size:14px;margin:0 0 20px}"
        + "input[type=file]{width:100%;margin-bottom:16px;color:#8b93a7}"
        + ".btn{background:#3478F6;color:#ffffff;border:0;border-radius:8px;"
        + "padding:12px 24px;font-size:15px;cursor:pointer;width:100%}"
        + "#st{color:#8b93a7;font-size:14px;margin-top:14px;min-height:18px}"
        + "</style></head><body><div class='card'>"
        + "<h1>FMSP Share</h1>"
        + "<p>Files land in the FMSP shared folder</p>"
        + "<input type='file' id='f' multiple>"
        + "<button class='btn' onclick='up()'>Upload</button>"
        + "<div id='st'></div>"
        + "<script>"
        + "async function up(){var fs=document.getElementById('f').files;"
        + "var ok=0,fail=0;var st=document.getElementById('st');"
        + "st.textContent='Uploading…';"
        + "for(var i=0;i<fs.length;i++){var f=fs[i];"
        + "try{var r=await fetch('/upload/'+encodeURIComponent(f.name)+'?token=" + safe_token + "',"
        + "{method:'PUT',body:f});"
        + "if(r.ok){ok++;}else{fail++;}}catch(e){fail++;}}"
        + "st.textContent=ok+' file(s) uploaded'+(fail?(' , '+fail+' failed'):'')}"
        + "</script>"
        + "<p>Shared on port " + string(port) + "</p>"
        + "</div></body></html>";
    return html;
}

// ---------------------------------------------------------------------------
// LAN address + stop flag
// ---------------------------------------------------------------------------

/// Best-effort LAN IPv4 via ipconfig (Windows): first 192.168.* or 10.*
/// address found. Falls back to loopback when exec fails or nothing matches.
public fn lan_ip() -> string {
    try {
        let r = exec_capture("ipconfig", [], 5000);
        if r.is_ok() {
            let text = string(r.unwrap()["stdout"]);
            for line in text.split("\n") {
                let t = string(line).trim();
                if not t.contains("IPv4") {
                    continue;
                }
                let ci = t.index_of(":");
                if ci < 0 {
                    continue;
                }
                let addr = t.slice(ci + 1, len(t)).trim();
                if addr.starts_with("192.168.") or addr.starts_with("10.") {
                    return addr;
                }
            }
        }
    } catch (_e) {}
    return "127.0.0.1";
}

/// Sentinel file that tells the worker fiber to shut down. The worker deletes
/// it on exit, so callers can wait for a clean stop by watching for its
/// disappearance.
public fn stop_flag_path(share_dir: string) -> string {
    return share_dir + "/.share_stop";
}

// ---------------------------------------------------------------------------
// Server lifecycle
// ---------------------------------------------------------------------------

/// Create share_dir if missing, bind 0.0.0.0:<port> (probing port+1..port+10
/// when busy), spawn the accept worker and return {link, port, dir}.
/// Returns a studio Result map.
public fn start(share_dir: string, port: int, token: string = "") -> map {
    let share_token = string(token).trim();
    if share_token == "" {
        share_token = make_share_token();
    }
    if share_token == "" {
        return errors.err_result(
            errors.make("E_LANSHARE_TOKEN", "cannot create a share token")
        );
    }
    dir_create(share_dir);
    if not is_dir(share_dir) {
        return errors.err_result(
            errors.make("E_LANSHARE_DIR", "cannot create share folder: " + share_dir)
        );
    }
    let listener = null;
    let actual_port = port;
    let attempt = 0;
    while attempt <= MAX_PORT_PROBES {
        let lr = ns.tp_listen("0.0.0.0", actual_port, {});
        if lr.is_ok() {
            listener = lr.unwrap();
            break;
        }
        attempt += 1;
        actual_port += 1;
    }
    if listener == null {
        return errors.err_result(
            errors.make(
                "E_LANSHARE_BIND",
                "no free port in range " + string(port) + ".." + string(port + MAX_PORT_PROBES)
            )
        );
    }
    let link = "http://" + lan_ip() + ":" + string(actual_port);
    spawn(fn() {
        worker_loop(listener, share_dir, actual_port, share_token);
    });
    return errors.ok_result(map(
        "link", link + "/?token=" + share_token,
        "port", actual_port,
        "dir", share_dir,
        "token", share_token
    ));
}

/// Ask the worker to shut down by creating the stop-flag file.
public fn stop(share_dir: string) -> map {
    let wr = write_file(stop_flag_path(share_dir), "stop");
    if wr.is_err() {
        return errors.err_result(
            errors.make("E_LANSHARE_STOP", "cannot write stop flag", string(wr.unwrap_err()))
        );
    }
    let waited = 0;
    while waited < STOP_WAIT_MS and file_exists(stop_flag_path(share_dir)) {
        sleep_ms(50);
        waited += 50;
    }
    if file_exists(stop_flag_path(share_dir)) {
        return errors.err_result(
            errors.make("E_LANSHARE_STOP", "share worker did not stop in time")
        );
    }
    return errors.ok_result(true);
}

/// Accept loop: serve one request per connection, watch the stop flag between
/// accepts, then close the listener and remove the flag on exit.
fn worker_loop(listener: map, share_dir: string, port: int, token: string) {
    let flag = stop_flag_path(share_dir);
    let running = true;
    while running {
        let ar = ns.tp_accept_timeout(listener, ACCEPT_WAIT_MS, {});
        if ar.is_ok() {
            serve_conn(ar.unwrap(), share_dir, port, token);
        } else {
            let emsg = string(ar.unwrap_err());
            if emsg.contains("closed") or file_exists(flag) {
                running = false;
            }
        }
    }
    ns.tp_close(listener);
    try {
        file_delete(flag);
    } catch (_e) {}
}

// ---------------------------------------------------------------------------
// Connection handling (one request per connection)
// ---------------------------------------------------------------------------

/// Handle a single connection; the connection is always closed afterwards so
/// one bad request can never wedge the worker.
fn serve_conn(conn: map, share_dir: string, port: int, token: string) {
    try {
        route_request(conn, share_dir, port, token);
    } catch (_e) {}
    ns.tp_close(conn);
}

fn route_request(conn: map, share_dir: string, port: int, token: string) {
    ns.tp_set_timeout(conn, CONN_TIMEOUT_MS);
    let deadline = now_ms() + REQUEST_DEADLINE_MS;
    // Read the head ONE BYTE at a time via raw read_exact: the head is ASCII
    // so text conversion is safe there, and no body bytes ever reach the
    // string rbuf (BUG-40). read_exact leaves rbuf untouched.
    let head = read_head_raw(conn, deadline);
    if len(head) == 0 {
        return;
    }
    let req_line = head;
    let rest_head = "";
    let le = head.index_of("\r\n");
    if le >= 0 {
        req_line = head.slice(0, le);
        rest_head = head.slice(le + 2, len(head));
    }
    let rl = parse_request_line(req_line);
    let method = string(rl["method"]);
    let path = string(rl["path"]);
    let content_length = 0;
    if len(rest_head) > 0 {
        for hline in rest_head.split("\r\n") {
            let cpos = string(hline).index_of(":");
            if cpos <= 0 {
                continue;
            }
            let key = string(hline).slice(0, cpos).trim().lower();
            let val = string(hline).slice(cpos + 1, len(hline)).trim();
            if key == "content-length" {
                content_length = parse_int_safe(val);
            }
        }
    }
    let supplied_token = query_value(path, "token");
    if token == "" or not ns.secure_equals(supplied_token, token) {
        send_response(conn, 401, "<html><body><h1>401 Unauthorized</h1></body></html>");
        return;
    }
    if (method == "PUT" or method == "POST") and path.starts_with("/upload") {
        if content_length > MAX_UPLOAD_BYTES {
            send_response(conn, 413, "<html><body><h1>413 Upload too large</h1></body></html>");
            return;
        }
        handle_upload(conn, path, content_length, share_dir);
    } elif method == "GET" or method == "HEAD" {
        let body = page_html(port, token);
        if method == "HEAD" {
            send_head(conn, 200);
        } else {
            send_response(conn, 200, body);
        }
    } else {
        send_response(conn, 404, "<html><body><h1>404 Not Found</h1></body></html>");
    }
}

/// Read the request head byte-by-byte with raw read_exact until "\r\n\r\n".
/// Each byte is UTF-8-decoded for the ASCII head text only — binary body
/// bytes never pass through a string (BUG-40).
fn read_head_raw(conn: map, deadline: int) -> string {
    let head = "";
    let i = 0;
    while i < MAX_HEAD_BYTES and now_ms() < deadline {
        let r = ns.tp_read_exact(conn, 1, {});
        if r.is_err() {
            break;
        }
        head = head + ns.bytes_to_string(r.unwrap()["data"]);
        if head.ends_with("\r\n\r\n") {
            break;
        }
        i += 1;
    }
    return head;
}

fn parse_int_safe(text: string) -> int {
    let out = 0;
    try {
        out = int(string(text).trim());
    } catch (_e) {
        return 0;
    }
    return out;
}

/// PUT/POST /upload/<name> with a raw byte body: save it verbatim.
fn handle_upload(conn: map, path: string, content_length: int, share_dir: string) {
    if content_length <= 0 {
        send_response(conn, 400, "<html><body><h1>400 Missing request body</h1></body></html>");
        return;
    }
    let prefix = "/upload/";
    let enc_name = "";
    let clean_path = decode_upload_path(path);
    if len(clean_path) > len(prefix) {
        enc_name = clean_path.slice(len(prefix), len(clean_path));
    }
    // Keep only the last path segment.
    let slash = last_index_of(enc_name, "/");
    if slash >= 0 {
        enc_name = enc_name.slice(slash + 1, len(enc_name));
    }
    let clean = sanitize_name(url_decode_ascii(enc_name));
    if len(clean) == 0 {
        clean = "file_upload";
    }
    let res = ns.tp_read_exact(conn, content_length, {});
    if res.is_err() {
        send_response(conn, 400, "<html><body><h1>400 Incomplete upload</h1></body></html>");
        return;
    }
    let data = res.unwrap()["data"];
    let destination = unique_upload_path(share_dir, clean);
    if destination == "" {
        send_response(conn, 409, "<html><body><h1>409 File name unavailable</h1></body></html>");
        return;
    }
    let wb = write_bytes(destination, data);
    if wb.is_err() {
        send_response(conn, 500, "<html><body><h1>500 Could not save file</h1></body></html>");
        return;
    }
    let shown = clean;
    let dslash = last_index_of(destination, "/");
    if dslash >= 0 {
        shown = destination.slice(dslash + 1, len(destination));
    }
    let msg = "<html><body><h1>Upload complete</h1><p>" + shown
        + " saved to the FMSP shared folder.</p>"
        + "<p><a href='/'>Back to upload page</a></p></body></html>";
    send_response(conn, 200, msg);
}

fn send_response(conn: map, status: int, body: string) {
    let reason = "OK";
    if status == 400 {
        reason = "Bad Request";
    } elif status == 404 {
        reason = "Not Found";
    } elif status == 401 {
        reason = "Unauthorized";
    } elif status == 409 {
        reason = "Conflict";
    } elif status == 413 {
        reason = "Payload Too Large";
    } elif status == 500 {
        reason = "Internal Server Error";
    }
    let head = "HTTP/1.1 " + string(status) + " " + reason + "\r\n"
        + "Content-Type: text/html; charset=utf-8\r\n"
        + "X-Content-Type-Options: nosniff\r\n"
        + "Referrer-Policy: no-referrer\r\n"
        + "Cache-Control: no-store\r\n"
        + "Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src 'self'; form-action 'self'\r\n"
        + "Content-Length: " + string(len(body)) + "\r\n"
        + "Connection: close\r\n\r\n";
    ns.tp_write(conn, head + body, {});
}

fn send_head(conn: map, status: int) {
    send_response(conn, status, "");
}
