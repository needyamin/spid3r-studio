// workspace/fmsp/views/LocalView.mt
// Clean 2-pane Documents & Windows-style File Manager:
//   Left pane:  Simple "My Files" hub (Search, Quick Access, Places/Drives, Favorites, Recents, LAN Share)
//   Right pane: Windows-style File & Folder Explorer (Breadcrumbs, Back/Forward/Up, Details/Grid view,
//               Sorting, Clipboard, inline Document Viewer/Editor).
// Collapses to a single column automatically on mobile/narrow viewports (< 860px).

import "studio/Components" as ui;
import "studio/State" as state;
import "components/FileRow" as row_comp;
import "models/FileEntry" as entry_model;

public fn LocalView() -> map {
    let path = entry_model.normalize_path(
        string(state.get_or("local_path", state.get_or("download_dir", "storage")))
    );
    let entries = state.get_list("local_entries");
    let ok_state = state.get_or("local_ok", false) == true;
    let loading = state.get_or("local_loading", false) == true;
    let has_remote = state.get_map("active_conn").len() > 0;
    let query = string(state.get_or("local_search", ""));
    let filter = string(state.get_or("local_filter", "all"));
    let view_mode = string(state.get_or("local_view_mode", "details"));
    let sort_key = string(state.get_or("local_sort_key", "name"));
    let sort_asc = state.get_or("local_sort_asc", true) == true;
    let share_link = string(state.get_or("share_link", ""));
    let clip_path = string(state.get_or("clip_path", ""));
    let clip_mode = string(state.get_or("clip_mode", ""));
    let places = state.get_list("places");
    let favorites = state.get_list("favorites");
    let recents = state.get_list("recents");

    let folders_n = 0;
    let files_n = 0;
    for e in entries {
        if e["is_dir"] == true {
            folders_n += 1;
        } else {
            files_n += 1;
        }
    }
    let visible = [];
    for e in entries {
        if filter == "folders" and e["is_dir"] != true {
            continue;
        }
        if filter == "files" and e["is_dir"] == true {
            continue;
        }
        if query == "" or string(e["name"]).lower().contains(query) {
            visible.push(e);
        }
    }

    let is_fav = false;
    for f in favorites {
        if entry_model.normalize_path(string(f)) == path {
            is_fav = true;
        }
    }

    // =========================================================================
    // LEFT PANE: Simple "My Files" Hub
    // =========================================================================
    let left_kids = [
        ui.navbar("My Files", [
            ui.iconbutton("📤", if share_link != "" {
                "share_stop" } else {
                "share_start"
            }, "primary", {
                "aria_label": if share_link != "" {
                    "Stop sharing" } else {
                    "Start sharing"
                }
            }),
        ]),
        search_row("Search files or folders", "local_search_field", query),
    ];

    left_kids.push(section_head("Quick access", ""));
    let ftp_status = if has_remote {
        "Connected" } else {
        "Not connected"
    };
    let share_status = if share_link != "" {
        "Active" } else {
        "Off"
    };
    let cats = [
        quick_card("🗄", "Files", string(files_n) + " files", "local_filter", "all"),
        quick_card("📁", "Folders", string(folders_n) + " folders", "local_filter", "folders"),
        quick_card("📤", "Share", share_status, if share_link != "" {
            "share_stop" } else {
            "share_start"
        }, ""),
        quick_card("🌐", "FTP", ftp_status, "go_ftp", ""),
    ];
    left_kids.push(ui.grid(cats, 2, 10, {
        "cls": "fmsp-grid"
    }));

    if places.len() > 0 {
        left_kids.push(section_head("Places & Drives", ""));
        let place_rows = [];
        for pl in places {
            let ppath = entry_model.normalize_path(string(pl["path"]));
            let active_cls = if ppath == path {
                "fmsp-place-row fmsp-place-active" } else {
                "fmsp-place-row"
            };
            place_rows.push(ui.row([
                ui.text(string(pl["icon"]), "body"),
                ui.node("text", {
                    "text": string(pl["label"]), "cls": "fmsp-place-label"
                }, []),
            ], {
                "cls": active_cls,
                "gap": 10,
                "onTap": "local_goto",
                "arg": ppath,
                "role": "button",
                "tabindex": "0",
                "aria_label": "Open " + string(pl["label"])
            }));
        }
        left_kids.push(ui.card(place_rows, {
            "padding": 8
        }));
    }

    if favorites.len() > 0 {
        left_kids.push(section_head("Favorites", string(favorites.len())));
        let fav_rows = [];
        for fav in favorites {
            let fp = entry_model.normalize_path(string(fav));
            let flbl = entry_model.base_name(fp);
            if flbl == "" {
                flbl = fp;
            }
            let active_cls = if fp == path {
                "fmsp-place-row fmsp-place-active" } else {
                "fmsp-place-row"
            };
            fav_rows.push(ui.row([
                ui.text("★", "body"),
                ui.node("text", {
                    "text": flbl, "cls": "fmsp-place-label"
                }, []),
            ], {
                "cls": active_cls,
                "gap": 10,
                "onTap": "local_goto",
                "arg": fp,
                "role": "button",
                "tabindex": "0",
                "aria_label": "Open favorite " + flbl
            }));
        }
        left_kids.push(ui.card(fav_rows, {
            "padding": 8
        }));
    }

    if recents.len() > 0 {
        left_kids.push(section_head("Recent documents", string(recents.len())));
        let rec_rows = [];
        for rp in recents {
            let rs = string(rp);
            let rname = entry_model.base_name(rs);
            let rk = entry_model.kind_of(rname, false);
            rec_rows.push(ui.row([
                ui.text(string(rk["glyph"]), "body"),
                ui.node("text", {
                    "text": rname, "cls": "fmsp-place-label"
                }, []),
            ], {
                "cls": "fmsp-place-row",
                "gap": 10,
                "onTap": "recent_open",
                "arg": rs,
                "role": "button",
                "tabindex": "0",
                "aria_label": "Open recent " + rname
            }));
        }
        left_kids.push(ui.card(rec_rows, {
            "padding": 8
        }));
    }

    if share_link != "" {
        left_kids.push(
            ui.card([ui.text("Wi-Fi Share Active", "title"), ui.text(share_link, "mono"), ui.row([ui.button("Open", "share_open", "primary"), ui.button("Copy", "share_copy", "secondary"), ui.button("Stop", "share_stop", "danger")], {
                "gap": 6
            })], {
                "padding": 12
            })
        );
    }

    // =========================================================================
    // RIGHT PANE: Windows-Style File & Folder Explorer View
    // =========================================================================
    let right_kids = [];

    // 1. Navigation & Breadcrumb Address Bar
    let crumbs = entry_model.breadcrumbs_of(path);
    let crumb_nodes = [];
    let ci = 0;
    for c in crumbs {
        if ci > 0 {
            crumb_nodes.push(ui.node("text", {
                "text": "›", "cls": "fmsp-crumb-sep"
            }, []));
        }
        crumb_nodes.push(ui.button(string(c["label"]), "local_crumb", "ghost", {
            "arg": string(c["path"]),
            "cls": "fmsp-crumb",
            "aria_label": "Go to " + string(c["label"])
        }));
        ci += 1;
    }

    right_kids.push(ui.row([
        ui.iconbutton("←", "local_back", "surface", {
            "aria_label": "Back"
        }),
        ui.iconbutton("→", "local_forward", "surface", {
            "aria_label": "Forward"
        }),
        ui.iconbutton("⬆", "local_up", "surface", {
            "aria_label": "Up one folder"
        }),
        ui.iconbutton("🔄", "local_refresh", "surface", {
            "aria_label": "Refresh folder"
        }),
        ui.row(crumb_nodes, {
            "cls": "fmsp-breadcrumbs", "gap": 2
        }),
        ui.iconbutton(if is_fav {
            "★" } else {
            "☆"
        }, "local_fav_toggle", if is_fav {
            "primary" } else {
            "surface"
        }, {
            "arg": path,
            "aria_label": if is_fav {
                "Remove folder from favorites" } else {
                "Add folder to favorites"
            }
        }),
    ], {
        "cls": "fmsp-nav-strip", "gap": 6
    }));

    // 2. Action & Sort / View Toolbar
    let tool_left = [
        ui.button("+ New", "quick_open", "primary", {
            "cls": "fmsp-pill fmsp-pill-active",
            "aria_label": "Create new folder or document"
        }),
    ];
    if clip_path != "" {
        let paste_lbl = if clip_mode == "cut" {
            "📋 Move here: " + entry_model.base_name(clip_path)
        } else {
            "📋 Paste: " + entry_model.base_name(clip_path)
        };
        tool_left.push(ui.button(paste_lbl, "local_paste", "secondary", {
            "cls": "fmsp-pill",
            "aria_label": "Paste from clipboard"
        }));
    }
    if filter != "all" {
        tool_left.push(ui.button("Filter: " + filter + " ×", "local_filter", "secondary", {
            "arg": "all",
            "cls": "fmsp-pill",
            "aria_label": "Clear filter"
        }));
    }

    let arrow = if sort_asc {
        " ↑" } else {
        " ↓"
    };
    let tool_right = [
        sort_pill("Name", "name", sort_key, arrow),
        sort_pill("Type", "type", sort_key, arrow),
        sort_pill("Size", "size", sort_key, arrow),
        sort_pill("Date", "mtime", sort_key, arrow),
        ui.button("☰ Details", "local_view_mode", "ghost", {
            "arg": "details",
            "cls": if view_mode == "details" {
                "fmsp-pill fmsp-pill-active" } else {
                "fmsp-pill"
            },
            "aria_label": "Details list view"
        }),
        ui.button("⊞ Icons", "local_view_mode", "ghost", {
            "arg": "grid",
            "cls": if view_mode == "grid" {
                "fmsp-pill fmsp-pill-active" } else {
                "fmsp-pill"
            },
            "aria_label": "Large icons grid view"
        }),
    ];

    right_kids.push(ui.row([
        ui.row(tool_left, {
            "cls": "fmsp-toolbar-group", "gap": 6
        }),
        ui.row(tool_right, {
            "cls": "fmsp-toolbar-group", "gap": 4
        }),
    ], {
        "cls": "fmsp-toolbar", "gap": 8
    }));

    // 3. Inline Document Viewer / Editor Panel (when a file is open)
    let viewer_panel = build_viewer_panel();
    if viewer_panel != null {
        right_kids.push(viewer_panel);
    }

    // 4. Loading / Error / Empty States
    if loading {
        right_kids.push(ui.spinner(24, "Reading " + path));
    }

    if not loading and state.get_or("local_error", "") != "" {
        right_kids.push(
            ui.card_text("Cannot read folder", string(state.get_or("local_error", "")))
        );
        right_kids.push(ui.button("Retry", "local_refresh", "secondary"));
    }

    if not loading and ok_state and visible.len() == 0 {
        if query != "" {
            right_kids.push(ui.empty("🔍", "No matches", "Nothing matches \"" + query + "\"."));
        } elif filter == "folders" {
            right_kids.push(ui.empty("📁", "No folders", "This folder has no subfolders."));
        } elif filter == "files" {
            right_kids.push(ui.empty("📄", "No files", "This folder has no files."));
        } else {
            right_kids.push(
                ui.empty(
                    "📂",
                    "This folder is empty",
                    "Create a folder or document, drag files here, or upload via Wi-Fi Share."
                )
            );
        }
    }

    // 5. Windows-Style File & Folder Listing
    if not loading and ok_state and visible.len() > 0 {
        if view_mode == "grid" {
            let tiles = [];
            for e in visible {
                tiles.push(row_comp.WinGridTile(e, build_entry_actions(e, has_remote, true), "local_open"));
            }
            right_kids.push(ui.node("column", {
                "cls": "fmsp-win-grid"
            }, tiles));
        } else {
            // Windows Explorer Details column headers
            right_kids.push(ui.row([
                ui.node("text", {
                    "text": "Name" + if sort_key == "name" {
                        arrow } else {
                        ""
                    }, "cls": "fmsp-win-head-col"
                }, []),
                ui.node("text", {
                    "text": "Type" + if sort_key == "type" {
                        arrow } else {
                        ""
                    }, "cls": "fmsp-win-head-col"
                }, []),
                ui.node("text", {
                    "text": "Size" + if sort_key == "size" {
                        arrow } else {
                        ""
                    }, "cls": "fmsp-win-head-col"
                }, []),
                ui.node("text", {
                    "text": "Date modified" + if sort_key == "mtime" {
                        arrow } else {
                        ""
                    }, "cls": "fmsp-win-head-col"
                }, []),
                ui.node("text", {
                    "text": "Actions", "cls": "fmsp-win-head-col"
                }, []),
            ], {
                "cls": "fmsp-details-head", "gap": 8
            }));
            let rows = [];
            for e in visible {
                rows.push(row_comp.WinDetailsRow(e, build_entry_actions(e, has_remote, false), "local_open"));
            }
            right_kids.push(ui.column(rows, {
                "cls": "fmsp-win-list", "gap": 2
            }));
        }
    }

    // 6. Windows-Style Status Bar
    right_kids.push(ui.row([
        ui.text(string(visible.len()) + " items (" + string(folders_n) + " folders, " + string(files_n) + " files)", "caption"),
        ui.text(path, "mono"),
    ], {
        "cls": "fmsp-statusbar", "gap": 8
    }));

    // =========================================================================
    // COMBINE 2-PANE WORKSPACE + MODALS
    // =========================================================================
    let workspace = ui.node("column", {
        "cls": "fmsp-workspace"
    }, [
        ui.column(left_kids, {
            "cls": "fmsp-sidebar", "gap": 14
        }),
        ui.column(right_kids, {
            "cls": "fmsp-explorer", "gap": 12
        }),
    ]);

    let page_kids = [
        workspace,
        ui.fab("＋", "quick_open", {
            "aria_label": "Create a folder or document"
        }),
    ];

    if state.get_or("quick_open", false) == true {
        page_kids.push(
            ui.sheet([ui.text("Create", "title"), ui.text("Add an item in " + path, "muted"), ui.input("Name", "quick_name_field", string(state.get_or("quick_name", "")), "text", {
                "id": "quick-name-input"
            }), ui.button("New folder", "quick_exec", "primary", {
                "arg": "folder"
            }), ui.button("New document (.txt / .md)", "quick_exec", "secondary", {
                "arg": "file"
            }), ui.button("Cancel", "quick_close", "ghost")], {
                "onDismiss": "quick_close"
            })
        );
    }

    if state.get_or("confirm_local_delete", "") != "" {
        page_kids.push(
            ui.confirm(
                "Delete item?",
                string(state.get_or("confirm_local_delete", "")) + " will be permanently removed from disk.",
                "local_delete_confirm",
                "local_delete_cancel",
                "Delete",
                "Cancel"
            )
        );
    }

    if string(state.get_or("rename_local_target", "")) != "" {
        page_kids.push(ui.dialog("Rename", "New name for " + string(state.get_or("rename_local_target", "")), [ui.input("New name", "local_rename_field", string(state.get_or("rename_local_name", "")), "text", {
            "id": "local-rename-input", "flex": 1
        }), ui.row([ui.button("Rename", "local_rename_exec", "primary"), ui.button("Cancel", "local_rename_cancel", "secondary")], {
            "gap": 8
        })], "local_rename_cancel"));
    }

    let props_item = state.get_map("props_item");
    if props_item.len() > 0 {
        page_kids.push(ui.dialog(
            string(props_item["glyph"]) + " " + string(props_item["name"]),
            "Type: " + string(props_item["type"]) + " · Size: " + string(props_item["size_label"]) + " · Modified: " + string(props_item["modified_label"]),
            [
                ui.text(string(props_item["path"]), "mono"),
                ui.row([
                    ui.button("Open with System App", "local_open_system", "primary", {
                        "arg": string(props_item["path"])
                    }),
                    ui.button("Close", "local_props_close", "secondary"),
                ], {
                    "gap": 8
                }),
            ],
            "local_props_close"
        ));
    }

    if state.get_or("confirm_editor_close", false) == true {
        page_kids.push(ui.confirm("Discard changes?", "Your unsaved edits will be lost.", "editor_discard", "editor_keep", "Discard", "Keep editing"));
    }
    if state.get_or("confirm_editor_leave", false) == true {
        page_kids.push(ui.confirm("Leave without saving?", "Your unsaved edits will be lost.", "editor_leave_discard", "editor_leave_cancel", "Discard", "Keep editing"));
    }

    let tmsg = string(state.get_or("toast_msg", ""));
    if tmsg != "" {
        page_kids.push(ui.toast(tmsg, string(state.get_or("toast_variant", "info")), "dismiss_toast"));
    }
    return ui.page(page_kids);
}

fn build_entry_actions(e: map, has_remote: bool, compact: bool) -> list {
    let ep = string(e["path"]);
    let is_d = e["is_dir"] == true;
    let name = string(e["name"]).lower();
    let acts = [];
    if not is_d and has_remote {
        acts.push({
            "icon": "📤", "event": "local_send_to_remote", "arg": ep, "variant": "primary", "label": "Send to FTP"
        });
    }
    if not compact {
        acts.push({
            "icon": "📋", "event": "local_copy_clip", "arg": ep, "variant": "ghost", "label": "Copy"
        });
        acts.push({
            "icon": "✂️", "event": "local_cut_clip", "arg": ep, "variant": "ghost", "label": "Cut"
        });
        if not is_d and name.ends_with(".zip") {
            acts.push({
                "icon": "📦", "event": "local_unzip", "arg": ep, "variant": "ghost", "label": "Extract zip"
            });
        } else if not is_d {
            acts.push({
                "icon": "🗜", "event": "local_zip", "arg": ep, "variant": "ghost", "label": "Compress to zip"
            });
        }
        acts.push({
            "icon": "ℹ️", "event": "local_props_open", "arg": ep, "variant": "ghost", "label": "Properties"
        });
    }
    acts.push({
        "icon": "✏️", "event": "local_rename_ask", "arg": ep, "variant": "ghost", "label": "Rename"
    });
    acts.push({
        "icon": "🗑️", "event": "local_delete_ask", "arg": ep, "variant": "ghost", "label": "Delete"
    });
    return acts;
}

fn build_viewer_panel() -> any {
    let vpath = string(state.get_or("viewer_path", state.get_or("editor_path", "")));
    if vpath == "" {
        return null;
    }
    let vkind = string(state.get_or("viewer_kind", "text"));
    let vprops = state.get_map("viewer_props");
    let vname = entry_model.base_name(vpath);
    let meta = "";
    if vprops.len() > 0 {
        meta = string(vprops["type"]) + " · " + string(vprops["size_label"]) + " · " + string(vprops["modified_label"]);
    }
    let head_btns = [
        ui.button("Open Externally", "local_open_system", "secondary", {
            "arg": vpath, "cls": "fmsp-pill"
        }),
        ui.button("Close", "viewer_close", "ghost", {
            "cls": "fmsp-pill"
        }),
    ];
    let kids = [
        ui.row([
            ui.column([
                ui.text(vname, "title"),
                ui.text(meta, "caption"),
            ], {
                "gap": 2
            }),
            ui.flex_spacer(),
            ui.row(head_btns, {
                "gap": 6
            }),
        ], {
            "gap": 8
        }),
    ];

    let verr = string(state.get_or("viewer_error", state.get_or("editor_error", "")));
    if verr != "" {
        kids.push(ui.card_text("Cannot preview document", verr));
        return ui.column(kids, {
            "cls": "fmsp-viewer", "gap": 10
        });
    }

    if vkind == "text" {
        let mode = string(state.get_or("viewer_mode", "edit"));
        let txt = string(state.get_or("editor_text", ""));
        let dirty = state.get_or("editor_dirty", false) == true;
        if mode == "preview" {
            kids.push(ui.node("text", {
                "text": txt, "cls": "fmsp-viewer-pre"
            }, []));
            kids.push(ui.row([
                ui.button("Edit Document", "viewer_toggle_mode", "primary"),
            ], {
                "gap": 8
            }));
        } else {
            kids.push(ui.form([
                ui.textarea("Document content", "editor_change", txt, {
                    "id": "fmsp-editor", "min_height": 220
                }),
                ui.row([
                    ui.button(if dirty {
                        "Save *" } else {
                        "Save"
                    }, "editor_save", "primary"),
                    ui.button("Read-Only View", "viewer_toggle_mode", "secondary"),
                    ui.button("Close", "editor_close", "ghost"),
                ], {
                    "gap": 8
                }),
            ], "editor_save"));
        }
    } else if vkind == "image" {
        let src = string(state.get_or("viewer_image_src", ""));
        if src != "" {
            kids.push(ui.image(src, {
                "cls": "fmsp-viewer-img", "alt": vname
            }));
        }
    } else if vkind == "zip" {
        let zentries = state.get_list("viewer_zip_entries");
        kids.push(ui.text(string(zentries.len()) + " item(s) inside archive:", "caption"));
        let zlines = [];
        for z in zentries {
            zlines.push(ui.text("• " + string(z), "mono"));
        }
        if zlines.len() > 0 {
            kids.push(ui.card(zlines, {
                "padding": 10
            }));
        }
        kids.push(ui.row([
            ui.button("Extract All Here", "viewer_extract_zip", "primary"),
        ], {
            "gap": 8
        }));
    } else {
        kids.push(ui.text("Use \"Open Externally\" to open this document in your default desktop app.", "muted"));
        kids.push(ui.text(vpath, "mono"));
    }

    return ui.column(kids, {
        "cls": "fmsp-viewer", "gap": 10
    });
}

fn sort_pill(label: string, key: string, active_key: string, arrow: string) -> map {
    let is_act = key == active_key;
    return ui.button(label + if is_act {
        arrow } else {
        ""
    }, "local_sort", "ghost", {
        "arg": key,
        "cls": if is_act {
            "fmsp-pill fmsp-pill-active" } else {
            "fmsp-pill"
        },
        "aria_label": "Sort by " + label
    });
}

fn styled_text(t: string, cls: string) -> map {
    return ui.node("text", {
        "text": t, "cls": cls
    }, []);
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
    let kids = [styled_text(title, "fmsp-section-title")];
    if count != "" {
        kids.push(styled_text(count, "fmsp-section-meta"));
    }
    return ui.row(kids, {
        "cls": "fmsp-section-head",
        "gap": 8
    });
}

fn quick_card(icon: string, title: string, status: string, event: string, arg: string) -> map {
    let props = {
        "padding": 10,
        "onTap": event,
        "cls": "fmsp-card-interactive",
        "aria_label": title + ", " + status,
        "role": "button",
        "tabindex": "0"
    };
    if arg != "" {
        props["arg"] = arg;
    }
    return ui.card([ui.row([ui.node("span", {
        "cls": "fmsp-icon-tile",
        "role": "img",
        "aria_label": title
    }, [ui.text(icon, "body")]), ui.column([ui.text(title, "title"), ui.text(status, "caption")], {
        "gap": 0
    })], {
        "gap": 10
    })], props);
}
