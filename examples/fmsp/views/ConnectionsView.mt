// workspace/fmsp/views/ConnectionsView.mt
// Connections: reference-derived server list plus the working local-network
// sharing card and FTP add/edit form.

import "studio/Components" as ui;
import "studio/State" as state;
import "components/ConnectionCard" as card_comp;

public fn ConnectionsView() -> map {
    let conns = state.get_list("conns");
    let caps = state.get_map("caps");
    let active_id = string(state.get_or("active_conn_id", ""));
    let editing = string(state.get_or("conn_editing", ""));
    let query = string(state.get_or("conn_search", ""));

    let visible = [];
    for c in conns {
        if query == "" or string(c["label"]).lower().contains(query) or string(c["host"]).lower().contains(query) {
            visible.push(c);
        }
    }

    let kids = [
    ui.navbar("Connections", [ui.button(if editing != "" {
        "Editing…" } else {
        "Add service"
    }, "conn_add_open", "primary", {
        "aria_label": "Add a saved FTP service"
    })]),
    search_row("Search connections", "conn_search_field", query),
    ];

    if caps != null and caps.has("error") {
        kids.push(ui.card_text("FTP engine unavailable", string(caps["error"])));
    }

    kids.push(section_head("FTP servers", string(visible.len()) + " saved"));
    if visible.len() == 0 {
        kids.push(
            ui.empty(
                "🌐",
                "No saved connections",
                "Add your first FTP server with the button above."
            )
        );
    } else {
        let rows = [];
        let i = 0;
        for c in visible {
            if i > 0 {
                rows.push(ui.divider());
            }
            rows.push(card_comp.ConnectionCard(c, string(c["id"]) == active_id));
            i += 1;
        }
        kids.push(ui.card(rows, {
            "padding": 8
        }));
    }

    let share_link = string(state.get_or("share_link", ""));
    kids.push(section_head("Local network", if share_link != "" {
        "Active" } else {
        "Ready"
    }));
    let wifi_row = ui.row([ui.node("span", {
        "cls": "fmsp-icon-tile fmsp-folder",
        "role": "img",
        "aria_label": "Wi-Fi transfer"
    }, [ui.text("📤", "body")]), ui.column([ui.text("Wi-Fi transfer", "title"), ui.text(if share_link != "" {
        share_link } else {
        "Start sharing from My Files"
    }, "mono")], {
        "gap": 0
    })], {
        "gap": 10
    });
    if share_link != "" {
        kids.push(ui.card([wifi_row, ui.spacer(4), ui.row([ui.button("Open", "share_open", "primary"), ui.button("Copy link", "share_copy", "secondary"), ui.button("Stop", "share_stop", "danger")], {
            "gap": 8
        })], {
            "padding": 12
        }));
    } else {
        kids.push(ui.card([wifi_row, ui.spacer(4), ui.button("Start sharing", "share_start", "primary")], {
            "padding": 12
        }));
    }

    if state.get_or("conn_add_open", false) == true or editing != "" {
        kids.push(add_form_dialog());
    }

    if state.get_or("confirm_conn_delete", "") != "" {
        kids.push(
            ui.confirm(
                "Remove this connection?",
                "The saved server entry will be deleted. Files on the server are not touched.",
                "conn_confirm_delete",
                "conn_cancel_delete",
                "Remove",
                "Cancel"
            )
        );
    }

    let tmsg = string(state.get_or("toast_msg", ""));
    if tmsg != "" {
        kids.push(ui.toast(tmsg, string(state.get_or("toast_variant", "info")), "dismiss_toast"));
    }
    return ui.page(kids);
}

fn search_row(placeholder: string, event: string, value: string) -> map {
    return ui.row([ui.text("🔍", "body"), ui.input(placeholder, event, value, "search", {
        "aria_label": placeholder
    })], {
        "cls": "fmsp-search",
        "gap": 8
    });
}

fn section_head(title: string, count: string) -> map {
    return ui.row([ui.node("text", {
        "text": title, "cls": "fmsp-section-title"
    }, []), ui.node("text", {
        "text": count, "cls": "fmsp-section-meta"
    }, [])], {
        "cls": "fmsp-section-head",
        "gap": 8
    });
}

fn add_form_dialog() -> map {
    let editing = string(state.get_or("conn_editing", ""));
    let draft = state.get_map("conn_draft");
    let dlabel = "";
    let dhost = "";
    let dport = "";
    let duser = "";
    let dpass = "";
    if draft.len() > 0 {
        dlabel = string(draft["label"]);
        dhost = string(draft["host"]);
        dport = string(draft["port"]);
        duser = string(draft["user"]);
        dpass = string(draft["pass"]);
    }
    let actions = [
    ui.form([ui.input("Name", "conn_field", dlabel, "text", {
        "arg": "label", "id": "conn-label-input"
    }), ui.input("Host", "conn_field", dhost, "text", {
        "arg": "host", "id": "conn-host-input"
    }), ui.input("Port (optional, default 21)", "conn_field", dport, "text", {
        "arg": "port"
    }), ui.input("Username (optional)", "conn_field", duser, "text", {
        "arg": "user"
    }), ui.input("Password (optional)", "conn_field", dpass, "password", {
        "arg": "pass"
    }), ui.row([ui.button(if editing != "" {
        "Save changes" } else {
        "Save service"
    }, "conn_save", "primary", {
        "flex": 1
    }), if editing != "" {
        ui.button("Cancel", "conn_cancel_edit", "secondary") } else {
        ui.button("Close", "conn_add_close", "ghost")
    }], {
        "gap": 8
    })], "conn_save"),
    ];
    let ferr = string(state.get_or("conn_form_error", ""));
    if ferr != "" {
        actions.push(ui.text(ferr, "muted"));
    }
    return ui.dialog(
        if editing != "" {
            "Edit service" } else {
            "Add service"
        },
        "FTP server details. FTP transfers are unencrypted; use a trusted network.",
        actions,
        if editing != "" {
            "conn_cancel_edit" } else {
            "conn_add_close"
        }
    );
}
