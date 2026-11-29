// tests/gui_center.mt
// Verification suite for minimal 3-tab SPID3R App Studio Control Panel (core/gui/),
// official core/app_studio.svg logo, multi-kind project discovery, Core Diagnostics/Recovery/Plugins,
// and all 3 Control Panel views (Projects, Build, Setup).

import "studio/App" as appkit;
import "studio/Render" as render;
import "studio/State" as state;
import "studio/Theme" as theme;
import "core/Diagnostics" as diag;
import "core/Recovery" as recovery;
import "core/Plugins" as plugins;
import "gui/Jobs" as jobs;
import "gui/Toolchain" as tc;
import "gui/models/StudioModel" as model;
import "gui/controllers/StudioController" as ctrl;
import "gui/app" as cc;
import "gui/pages/Projects" as p_proj;
import "gui/pages/Platforms" as p_plat;
import "gui/pages/Doctor" as p_doc;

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
    // 1. 3-Layer architecture directories & catalogs + official logo
    model.init_architecture_dirs();
    check(is_dir("frameworks"), "Layer 1 frameworks/ directory exists");
    check(is_dir("packages"), "Layer 1 packages/ catalog exists");
    check(is_dir("docs"), "Layer 1 docs/ directory exists");
    check(is_dir("examples"), "Layer 1 examples/ directory exists");
    check(is_dir("core"), "Layer 1 core/ directory exists");
    check(file_exists("core/app_studio.svg"), "core/app_studio.svg official logo exists");
    check(file_exists("frameworks/registry.json"), "frameworks/registry.json exists");
    check(
        file_exists("packages/catalog.json"),
        "packages/catalog.json exists"
    );
    check(
        file_exists("docs/guides/getting-started.md") and file_exists(
            "docs/guides/development-workflow.md"
        ) and file_exists(
            "docs/tutorials/matrix-language-tutorial.md"
        ),
        "docs/ guides and tutorials exist"
    );
    for doc_entry in model.documentation_catalog() {
        check(
            file_exists(string(doc_entry["path"])),
            "documentation_catalog path exists: " + string(doc_entry["path"])
        );
    }

    let tiers = model.architecture_tiers();
    check(tiers.len() == 6, "StudioModel.architecture_tiers returns all 6 layout tiers");

    // 2. Core Diagnostics, Recovery & Plugins verification
    let sample_err = "error[parser]: expected ';' after let, found keyword 'elif'\n  --> app.mt:12:33\nerror[parser]: unexpected '}'\n  --> app.mt:12:70\nerror[parser]: unexpected '}'\n  --> app.mt:12:70";
    let d_rep = diag.analyze_output(sample_err, "app.mt");
    check(
        string(d_rep["status"]) == "error" and int(d_rep["error_count"]) == 2,
        "Diagnostics deduplicates repeated BUG-06 parser errors"
    );
    let d_items = d_rep["items"];
    check(
        type_of(d_items) == "list" and d_items.len() == 2 and string(d_items[0]["suggestion"]).contains("BUG-06"),
        "Diagnostics maps BUG-06 elif error to actionable suggestion"
    );

    let bom_stripped = recovery.strip_utf8_bom_text("hello");
    check(bom_stripped == "hello", "Recovery strip_utf8_bom_text preserves clean UTF-8");

    let exts = plugins.core_extensions();
    check(exts.len() >= 6, "Core Plugins registry lists active engine extensions");

    // 3. Non-blocking UI refresh hook, Option 1 removal of Editor & host.html check
    appkit.request_render();
    check(file_exists("core/gui/host.html"), "core/gui/host.html desktop stylesheet exists");
    check(
        not file_exists("core/gui/pages/Editor.mt") and not file_exists(
            "core/gui/pages/RunServe.mt"
        ) and not file_exists("core/gui/pages/Docs.mt"),
        "Minimal 3-tab Control Panel omits redundant Editor/RunServe/Docs pages"
    );
    check(
        file_exists("docs/documentation.html"),
        "docs/documentation.html exists"
    );

    // 4. Project discovery, multi-kind detection & MVC Controller operations
    let projs = jobs.discover_projects();
    let has_demo = false;
    for p in projs {
        if string(p) == "examples/demo" {
            has_demo = true;
        }
    }
    check(has_demo, "discover_projects locates examples/demo");

    let info = jobs.project_info("examples/demo");
    check(string(info["name"]) == "Studio Demo", "project_info reads Studio Demo name");
    check(string(info["bundle_id"]) == "sh.appstudio.demo", "project_info reads bundleID");
    check(string(info["kind"]) == "ui_app", "examples/demo detected as ui_app");

    ctrl.switch_project("examples/demo");
    check(
        string(state.get_or("active_project", "")) == "examples/demo",
        "StudioController.switch_project sets active_project"
    );
    let active_info = state.get_or("proj_info", {
    });
    check(
        type_of(active_info) == "map" and string(active_info["kind"]) == "ui_app",
        "StudioController.switch_project updates proj_info kind"
    );

    // CLI project scaffolding + multi-kind & tests/ detection
    let tmp_cli = "examples/_test_cli_ctrl";
    if is_dir(tmp_cli) {
        dir_remove(tmp_cli);
    }
    let cli_ok = jobs.create_cli_project("TestCliCtrl", tmp_cli);
    check(cli_ok and is_dir(tmp_cli), "create_cli_project scaffolds scratch CLI project");
    let cli_info = jobs.project_info(tmp_cli);
    check(
        string(cli_info["kind"]) == "cli" and cli_info["has_spider_toml"] == true,
        "project_info detects CLI / Service kind from spider.toml + main.mt"
    );
    check(
        cli_info["has_tests"] == true and int(cli_info["test_count"]) == 1,
        "project_info discovers tests/*.mt inside CLI project"
    );
    let cli_projs = jobs.discover_projects();
    let has_cli = false;
    for p in cli_projs {
        if string(p) == tmp_cli {
            has_cli = true;
        }
    }
    check(not has_cli, "discover_projects skips _test_* scratch dirs");
    check(
        jobs.open_in_vscode("examples/_nonexistent_path_xyz") == false,
        "open_in_vscode validates missing paths safely"
    );
    check(
        jobs.open_folder("examples/_nonexistent_path_xyz") == false,
        "open_folder validates missing paths safely"
    );
    if is_dir(tmp_cli) {
        dir_remove(tmp_cli);
    }

    // 5. Log buffer capping & test summary parser
    let capped = jobs.cap_logs(["a", "b"], "c\nd\ne", 3);
    check(
        capped.len() == 3 and string(capped[2]) == "e",
        "cap_logs retains newest lines within cap"
    );

    let parsed = jobs.parse_test_summary(
        "[1/3] checking formatting across 53 files...\n  checked 53 files cleanly\npassed: 183  failed: 0\npassed: 36  failed: 0\nall 5 test suites passed."
    );
    check(
        parsed["fmt_ok"] == true and parsed["check_ok"] == true,
        "parse_test_summary detects fmt & check"
    );
    check(
        int(parsed["suites"]) == 2 and int(parsed["passed"]) == 219 and parsed["all_ok"] == true,
        "parse_test_summary counts suites & assertions"
    );

    // 6. Toolchain readiness & recommendation engine
    let partial_checks = [
    {
        "id": "spid3r", "name": "Spid3r CLI", "category": "Core", "status": "ok", "detail": "1.5.0", "required_for": "All", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "wsl2", "name": "WSL2", "category": "iOS", "status": "ok", "detail": "Available", "required_for": "iOS", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "xtool", "name": "xtool 1.24.0", "category": "iOS", "status": "missing", "detail": "Not cached", "required_for": "iOS", "recommendation": "Install xtool", "action_kind": "install", "action_label": "Install", "action_arg": "install_xtool", "cmd_hint": ""
    }
    ,
    {
        "id": "swift_wsl", "name": "Swift", "category": "iOS", "status": "ok", "detail": "6.4.3", "required_for": "iOS", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "darwin_sdk", "name": "Darwin SDK", "category": "iOS", "status": "ok", "detail": "darwin", "required_for": "iOS", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "usbmuxd", "name": "usbmuxd", "category": "iOS", "status": "ok", "detail": "/usr/sbin/usbmuxd", "required_for": "iOS", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "ideviceinstaller", "name": "ideviceinstaller", "category": "iOS", "status": "ok", "detail": "/usr/bin/ideviceinstaller", "required_for": "iOS", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "usbipd", "name": "usbipd", "category": "iOS", "status": "ok", "detail": "5.3.0", "required_for": "iOS", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "apple_auth", "name": "Apple Auth", "category": "iOS", "status": "ok", "detail": "ok", "required_for": "iOS", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "java", "name": "Java JDK", "category": "Android", "status": "missing", "detail": "Not installed", "required_for": "Android", "recommendation": "Install OpenJDK", "action_kind": "install", "action_label": "Install", "action_arg": "install_jdk", "cmd_hint": ""
    }
    ,
    {
        "id": "gradle", "name": "Gradle", "category": "Android", "status": "missing", "detail": "Not installed", "required_for": "Android", "recommendation": "Install Gradle", "action_kind": "install", "action_label": "Install", "action_arg": "install_gradle", "cmd_hint": ""
    }
    ,
    {
        "id": "adb", "name": "ADB", "category": "Android", "status": "ok", "detail": "1.0.41", "required_for": "Android", "recommendation": "", "action_kind": "none", "action_label": "", "action_arg": "", "cmd_hint": ""
    }
    ,
    {
        "id": "android_home", "name": "ANDROID_HOME", "category": "Android", "status": "missing", "detail": "Not set", "required_for": "Android", "recommendation": "Download Android Studio", "action_kind": "open_url", "action_label": "Download", "action_arg": "https://developer.android.com/studio", "cmd_hint": ""
    }
    ,
    ];
    let rd = tc.evaluate_readiness(partial_checks);
    check(
        rd["desktop_ok"] == true and rd["web_ok"] == true,
        "Desktop & Web ready when spid3r ok"
    );
    check(
        int(rd["ios_missing"]) == 1 and rd["ios_ok"] == false,
        "iOS detects 1 missing dependency"
    );
    check(
        int(rd["android_missing"]) == 3 and rd["android_ok"] == false,
        "Android detects 3 missing dependencies"
    );
    let recs = tc.build_recommendations(partial_checks);
    check(recs.len() == 4, "build_recommendations filters exact non-ok items");

    // 7. Render all 3 Minimal Control Panel Views cleanly (dark + light, official logo, no mobile tabbar)
    state.set("active_project", "examples/demo");
    state.set("proj_info", info);
    state.set("env_checks", partial_checks);
    state.set("readiness", rd);

    theme.mode("dark");
    let proj_dark = render.document(p_proj.Projects(), [], 0);
    check(
        proj_dark.contains("cc-shell cc-dark") and proj_dark.contains("cc-brand-logo") and proj_dark.contains("SPID3R App Studio") and proj_dark.contains("cc-drawer"),
        "Projects renders dark shell with official SPID3R App Studio SVG logo"
    );
    check(
        proj_dark.contains("Your Projects") and proj_dark.contains("Quick Actions") and proj_dark.contains("Open in VS Code") and not proj_dark.contains("Source Editor") and not proj_dark.contains("class=\"tabbar\""),
        "Projects renders clean 3-tab Control Panel without editor or mobile tabbar"
    );

    theme.mode("light");
    let pl_light = render.document(p_plat.Platforms(), [], 0);
    check(
        pl_light.contains("cc-shell cc-light") and pl_light.contains("Build Mode") and pl_light.contains("cc-plat-grid") and pl_light.contains("Desktop") and pl_light.contains("Android") and pl_light.contains("iOS"),
        "Build view renders light Build Mode + 2x2 platform cards"
    );

    let dc_html = render.document(p_doc.Doctor(), [], 0);
    check(
        dc_html.contains("SDK Setup") and dc_html.contains("cc-action-row") and dc_html.contains("Run Studio Tests"),
        "Setup view renders friendly SDK checklist and tools"
    );

    // 8. Export logs & diagnostic report to docs/logs/ and docs/reports/
    ctrl.export_diagnostic_logs();
    check(
        file_exists("docs/logs/studio-control-panel.log") and file_exists("docs/reports/latest-diagnostics.json"),
        "export_diagnostic_logs writes log and JSON report into docs/"
    );

    let rc = cc.studio_app().wasm_run("");
    check(rc == 0, "Control Panel studio_app().wasm_run('') exits 0");
    check(
        string(state.get_or("active_project", "")) != "",
        "boot_control_center sets active_project"
    );

    let theme_ev = "{\"event\":{\"sid\":\"flip_theme\",\"kind\":\"tap\",\"value\":null,\"arg\":null},\"theme\":{\"mode\":\"dark\"}}";
    let rc_flip = cc.studio_app().wasm_run(theme_ev);
    check(
        rc_flip == 0 and string(theme.token("mode")) == "light",
        "Control Panel flip_theme click toggles dark to light"
    );

    if is_dir("storage") {
        dir_remove("storage");
    }
    println("gui_center passed: " + string(pass_n) + "  failed: " + string(fail_n));
    return if fail_n == 0 {
        0
    } else {
        1
    };
}
