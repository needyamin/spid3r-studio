// workspace/fmsp/views/LocalView.mt
// Authentic "Documents by Readdle" 2-pane File Manager UI:
//   Left rail:  Quiet Readdle sidebar (My Files, Recents, Favorites, Folders,
//               Places & Drives, Connections, Wi-Fi Transfer).
//   Right pane: Crisp white Documents sheet with Windows-style File & Folder view
//               (Breadcrumbs, Back/Forward/Up, Search, Readdle segmented Grid/List
//               toggle, Sort, Clipboard, and inline Document Viewer/Editor).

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
    let tunnel_link = string(state.get_or("tunnel_link", ""));
    let tunnel_busy = state.get_or("tunnel_loading", false) == true;
    let is_mobile = state.get_or("ios_fs_active", false) == true;
    let tunnel_label = if is_mobile {
        "Public Tunnel" } else {
        "Cloudflare Tunnel"
    };
    let clip_path = string(state.get_or("clip_path", ""));
    let clip_paths = state.get_list("clip_paths");
    let clip_mode = string(state.get_or("clip_mode", ""));
    let select_mode = state.get_or("select_mode", false) == true;
    let selected_paths = state.get_list("selected_paths");
    let selected_set = {};
    for sp in selected_paths {
        selected_set[entry_model.normalize_path(string(sp))] = true;
    }
    let places = state.get_list("places");
    let favorites = state.get_list("favorites");
    let recents = state.get_list("recents");
    let sidebar_open = state.get_or("sidebar_open", false) == true;

    let folders_n = 0;
    let files_n = 0;
    let images_n = 0;
    let videos_n = 0;
    let audio_n = 0;
    let docs_n = 0;
    for e in entries {
        let is_d = e["is_dir"] == true;
        if is_d {
            folders_n += 1;
        } else {
            files_n += 1;
            let cat = entry_model.media_category(string(e["name"]), false);
            if cat == "image" {
                images_n += 1;
            } elif cat == "video" {
                videos_n += 1;
            } elif cat == "audio" {
                audio_n += 1;
            } elif cat == "doc" {
                docs_n += 1;
            }
        }
    }

    let visible = [];
    for e in entries {
        let is_d = e["is_dir"] == true;
        let cat = entry_model.media_category(string(e["name"]), is_d);
        if filter == "folders" and not is_d {
            continue;
        }
        if filter == "files" and is_d {
            continue;
        }
        if filter == "images" and cat != "image" {
            continue;
        }
        if filter == "videos" and cat != "video" {
            continue;
        }
        if filter == "audio" and cat != "audio" {
            continue;
        }
        if filter == "docs" and cat != "doc" {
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

    let folder_title = entry_model.base_name(path);
    if folder_title == "" {
        folder_title = path;
    }
    if filter == "recents" {
        folder_title = "Recents";
    } elif filter == "favorites" {
        folder_title = "Favorites";
    } elif filter == "folders" {
        folder_title = folder_title + " · Folders";
    } elif filter == "images" {
        folder_title = folder_title + " · Images";
    } elif filter == "videos" {
        folder_title = folder_title + " · Videos";
    } elif filter == "audio" {
        folder_title = folder_title + " · Audio";
    } elif filter == "docs" {
        folder_title = folder_title + " · Documents";
    }

    // =========================================================================
    // LEFT SIDEBAR: Authentic Documents by Readdle Navigation Rail
    // =========================================================================
    let left_kids = [
        ui.row([
            ui.node("span", {
                "cls": "fmsp-brand-icon", "role": "img", "aria_label": "Documents"
            }, [ui.text("📁", "body")]),
            ui.column([
                ui.node("text", {
                    "text": "My Files", "cls": "fmsp-brand-title"
                }, []),
                ui.node("text", {
                    "text": "FMSP Documents", "cls": "fmsp-brand-sub"
                }, []),
            ], {
                "gap": 0
            }),
            ui.flex_spacer(),
            ui.iconbutton("✕", "sidebar_close", "surface", {
                "cls": "fmsp-drawer-close",
                "aria_label": "Close sidebar"
            }),
        ], {
            "cls": "fmsp-brand-bar", "gap": 10
        }),
    ];

    // Group 1: MY FILES + MULTIMEDIA FILTERS
    let my_items = [
        side_head("My Files"),
        side_item("🗂", "All Files", string(entries.len()), "local_filter", "all", filter == "all"),
        side_item("🕒", "Recents", string(recents.len()), "local_filter", "recents", filter == "recents"),
        side_item("⭐", "Favorites", string(favorites.len()), "local_filter", "favorites", filter == "favorites"),
        side_item("📁", "Folders", string(folders_n), "local_filter", "folders", filter == "folders"),
        side_item("🖼", "Images", string(images_n), "local_filter", "images", filter == "images"),
        side_item("🎬", "Videos", string(videos_n), "local_filter", "videos", filter == "videos"),
        side_item("🎵", "Audio", string(audio_n), "local_filter", "audio", filter == "audio"),
        side_item("📄", "Documents", string(docs_n), "local_filter", "docs", filter == "docs"),
    ];
    left_kids.push(ui.column(my_items, {
        "cls": "fmsp-side-group", "gap": 2
    }));

    // Group 2: PLACES & DRIVES
    if places.len() > 0 {
        let pl_items = [side_head("Places & Drives")];
        for pl in places {
            let ppath = entry_model.normalize_path(string(pl["path"]));
            let is_cur = (filter == "all" or filter == "folders" or filter == "files") and ppath == path;
            pl_items.push(side_item(string(pl["icon"]), string(pl["label"]), "", "local_goto", ppath, is_cur));
        }
        if is_mobile {
            pl_items.push(side_item("🖼", "iPhone Photos", "Gallery", "photos_open", "", false));
        }
        left_kids.push(ui.column(pl_items, {
            "cls": "fmsp-side-group", "gap": 2
        }));
    }

    // Group 3: CLOUD & NETWORK (no Browser tab — Connections + Wi-Fi Transfer only)
    let net_items = [
        side_head("Cloud & Network"),
        side_item("☁️", "Connections", if has_remote {
            "On" } else {
            ""
        }, "go_services", "", false),
        side_item("📶", "Wi-Fi Transfer", if share_link != "" {
            "Live" } else {
            ""
        }, if share_link != "" {
            "share_stop" } else {
            "share_start"
        }, "", share_link != ""),
        side_item("🌐", tunnel_label, if tunnel_link != "" {
            "Live"
        } elif tunnel_busy {
            "…"
        } else {
            ""
        }, if tunnel_link != "" {
            "tunnel_stop" } else {
            "tunnel_start"
        }, "", tunnel_link != ""),
    ];
    left_kids.push(ui.column(net_items, {
        "cls": "fmsp-side-group", "gap": 2
    }));

    if share_link != "" {
        left_kids.push(
            ui.card([
                ui.text("Wi-Fi Transfer Active", "title"),
                ui.text(share_link, "mono"),
                ui.row([
                    ui.button("Open", "share_open", "primary"),
                    ui.button("Copy", "share_copy", "secondary"),
                    ui.button("Stop", "share_stop", "danger"),
                ], {
                    "gap": 6
                }),
            ], {
                "padding": 10
            })
        );
    }

    if tunnel_link != "" {
        left_kids.push(
            ui.card([
                ui.text(tunnel_label + " Live", "title"),
                ui.text(tunnel_link, "mono"),
                ui.row([
                    ui.button("Open", "tunnel_open", "primary"),
                    ui.button("Copy", "tunnel_copy", "secondary"),
                    ui.button("Stop", "tunnel_stop", "danger"),
                ], {
                    "gap": 6
                }),
            ], {
                "padding": 10
            })
        );
    } elif tunnel_busy {
        left_kids.push(
            ui.card([
                ui.spinner(18, "Opening " + tunnel_label + "…"),
            ], {
                "padding": 10
            })
        );
    }

    // =========================================================================
    // RIGHT PANE: Crisp Documents by Readdle Sheet + Windows File/Folder View
    // =========================================================================
    let right_kids = [];

    // 1. Top Header: Navigation + Title + Search + Actions
    right_kids.push(ui.row([
        ui.row([
            ui.iconbutton("☰", "sidebar_toggle", "surface", {
                "cls": "fmsp-menu-btn",
                "aria_label": "Toggle sidebar"
            }),
            ui.iconbutton("←", "local_back", "surface", {
                "aria_label": "Back"
            }),
            ui.iconbutton("→", "local_forward", "surface", {
                "aria_label": "Forward"
            }),
            ui.iconbutton("⬆", "local_up", "surface", {
                "aria_label": "Up one folder"
            }),
            ui.node("text", {
                "text": folder_title, "cls": "fmsp-exp-title"
            }, []),
        ], {
            "gap": 8
        }),
        ui.row([
            search_row("Search", "local_search_field", query),
            ui.iconbutton("🔄", "local_refresh", "surface", {
                "aria_label": "Refresh folder"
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
                    "Remove from favorites" } else {
                    "Add to favorites"
                }
            }),
        ], {
            "gap": 6
        }),
    ], {
        "cls": "fmsp-exp-top", "gap": 10
    }));

    // 2. Clickable Windows-Style Breadcrumbs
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
    right_kids.push(ui.row(crumb_nodes, {
        "cls": "fmsp-breadcrumbs", "gap": 2
    }));

    // 3. Readdle Toolbar: + New · Select · Paste · Sort · Segmented Grid/List Switcher
    let tool_left = [
        ui.button("+ New", "quick_open", "primary", {
            "cls": "fmsp-pill fmsp-pill-active",
            "aria_label": "Create new folder or document"
        }),
        ui.button("🖼 Photos", "photos_open", "secondary", {
            "cls": "fmsp-pill",
            "aria_label": "Browse iPhone Photos library"
        }),
        ui.button(if select_mode {
            "Done" } else {
            "☑ Select"
        }, "sel_mode_toggle", if select_mode {
            "primary" } else {
            "secondary"
        }, {
            "cls": if select_mode {
                "fmsp-pill fmsp-pill-active" } else {
                "fmsp-pill"
            },
            "aria_label": "Toggle multi-select mode"
        }),
    ];
    let clip_count = if clip_paths.len() > 0 {
        clip_paths.len()
    } elif clip_path != "" {
        1
    } else {
        0
    };
    if clip_count > 0 {
        let first_clip = if clip_paths.len() > 0 {
            string(clip_paths[0]) } else {
            clip_path
        };
        let paste_lbl = "Paste: " + entry_model.base_name(first_clip);
        if clip_count > 1 and clip_mode == "cut" {
            paste_lbl = "Move Here (" + string(clip_count) + ")";
        } elif clip_count > 1 {
            paste_lbl = "Paste Here (" + string(clip_count) + ")";
        } elif clip_mode == "cut" {
            paste_lbl = "Move Here: " + entry_model.base_name(first_clip);
        }
        tool_left.push(ui.button(paste_lbl, "local_paste", "primary", {
            "cls": "fmsp-pill fmsp-pill-active",
            "aria_label": "Move or paste items into this folder"
        }));
        tool_left.push(ui.button("✕", "clip_clear", "ghost", {
            "cls": "fmsp-pill",
            "aria_label": "Cancel move or copy"
        }));
    }

    let arrow = if sort_asc {
        " ↑" } else {
        " ↓"
    };
    let view_seg = ui.row([
        ui.button("☰ List", "local_view_mode", "ghost", {
            "arg": "details",
            "cls": if view_mode == "details" {
                "fmsp-seg-item fmsp-seg-active" } else {
                "fmsp-seg-item"
            },
            "aria_label": "Details list view"
        }),
        ui.button("⊞ Grid", "local_view_mode", "ghost", {
            "arg": "grid",
            "cls": if view_mode == "grid" {
                "fmsp-seg-item fmsp-seg-active" } else {
                "fmsp-seg-item"
            },
            "aria_label": "Icons grid view"
        }),
    ], {
        "cls": "fmsp-seg", "gap": 2
    });

    let tool_right = [
        sort_pill("Name", "name", sort_key, arrow),
        sort_pill("Kind", "type", sort_key, arrow),
        sort_pill("Size", "size", sort_key, arrow),
        sort_pill("Date", "mtime", sort_key, arrow),
        view_seg,
    ];

    right_kids.push(ui.row([
        ui.row(tool_left, {
            "cls": "fmsp-toolbar-group", "gap": 6
        }),
        ui.row(tool_right, {
            "cls": "fmsp-toolbar-group", "gap": 6
        }),
    ], {
        "cls": "fmsp-toolbar", "gap": 8
    }));

    // 3b. Multi-Select Bulk Action Bar (Move, Copy, Photos Gallery, iPhone Files, Share, Delete)
    if select_mode {
        let sel_n = selected_paths.len();
        let sel_btns = [
            ui.node("text", {
                "text": string(sel_n) + " selected", "cls": "fmsp-sel-count"
            }, []),
            ui.button("All", "sel_all", "secondary", {
                "cls": "fmsp-pill"
            }),
        ];
        if sel_n > 0 {
            sel_btns.push(ui.button("Clear", "sel_clear", "ghost", {
                "cls": "fmsp-pill"
            }));
            sel_btns.push(ui.button("📂 Move", "sel_move_start", "primary", {
                "cls": "fmsp-pill fmsp-pill-active"
            }));
            sel_btns.push(ui.button("📋 Copy", "sel_copy_start", "secondary", {
                "cls": "fmsp-pill"
            }));
            sel_btns.push(ui.button("🖼 Copy to Photos", "sel_photos_open", "primary", {
                "cls": "fmsp-pill fmsp-pill-active"
            }));
            sel_btns.push(ui.button("📁 Files", "sel_files_open", "secondary", {
                "cls": "fmsp-pill"
            }));
            sel_btns.push(ui.button("📤 Share", "sel_export", "secondary", {
                "cls": "fmsp-pill"
            }));
            sel_btns.push(ui.button("🗑 (" + string(sel_n) + ")", "sel_delete_ask", "danger", {
                "cls": "fmsp-pill fmsp-pill-danger"
            }));
        }
        right_kids.push(ui.row(sel_btns, {
            "cls": "fmsp-sel-bar", "gap": 6
        }));
    }

    // 4. Inline Document Viewer / Editor (when a document is open)
    let viewer_panel = build_viewer_panel();
    if viewer_panel != null {
        right_kids.push(viewer_panel);
    }

    // 5. Special Sidebar Views: Recents or Favorites
    if filter == "recents" {
        if recents.len() == 0 {
            right_kids.push(ui.empty("🕒", "No recent documents", "Files you open or edit will appear here for quick access."));
        } else {
            let rrows = [];
            for rp in recents {
                let rs = string(rp);
                let rname = entry_model.base_name(rs);
                let re = entry_model.make_entry(rname, false, 0, rs, 0);
                rrows.push(row_comp.FileRow(re, [], "recent_open"));
            }
            right_kids.push(ui.column(rrows, {
                "cls": "fmsp-win-list", "gap": 2
            }));
        }
    } elif filter == "favorites" {
        if favorites.len() == 0 {
            right_kids.push(ui.empty("⭐", "No favorites yet", "Tap the star button in any folder to pin it here."));
        } else {
            let frows = [];
            for fav in favorites {
                let fp = entry_model.normalize_path(string(fav));
                let flbl = entry_model.base_name(fp);
                if flbl == "" {
                    flbl = fp;
                }
                let fe = entry_model.make_entry(flbl, true, 0, fp, 0);
                frows.push(row_comp.FileRow(fe, [{
                    "icon": "★", "event": "local_fav_toggle", "arg": fp, "variant": "ghost", "label": "Unstar"
                }], "local_goto"));
            }
            right_kids.push(ui.column(frows, {
                "cls": "fmsp-win-list", "gap": 2
            }));
        }
    } else {
        // 6. Standard Windows-Style File & Folder View
        if loading {
            right_kids.push(ui.spinner(24, "Reading " + path));
        }

        if not loading and state.get_or("local_error", "") != "" {
            right_kids.push(ui.card_text("Cannot read folder", string(state.get_or("local_error", ""))));
            right_kids.push(ui.button("Retry", "local_refresh", "secondary"));
        }

        if not loading and ok_state and visible.len() == 0 {
            if query != "" {
                right_kids.push(ui.empty("🔍", "No matches", "Nothing matches \"" + query + "\"."));
            } elif filter != "all" {
                right_kids.push(ui.empty("📂", "No " + filter + " in this folder", "Try another folder or switch back to All Files."));
                right_kids.push(ui.button("Show All Files", "local_filter", "secondary", {
                    "arg": "all"
                }));
            } else {
                right_kids.push(ui.empty("📂", "This folder is empty", "Tap + to create a folder or document, or drag files here."));
            }
        }

        if not loading and ok_state and visible.len() > 0 {
            if view_mode == "grid" {
                let tiles = [];
                for e in visible {
                    let turl = thumb_for(e);
                    let ep = entry_model.normalize_path(string(e["path"]));
                    let is_sel = selected_set.has(ep);
                    let tile_acts = if select_mode {
                        []
                    } else {
                        build_entry_actions(e, has_remote, true)
                    };
                    tiles.push(row_comp.WinGridTile(e, tile_acts, "local_open", turl, select_mode, is_sel));
                }
                right_kids.push(ui.node("column", {
                    "cls": "fmsp-win-grid"
                }, tiles));
            } else {
                right_kids.push(ui.row([
                    ui.node("text", {
                        "text": "Name" + if sort_key == "name" {
                            arrow } else {
                            ""
                        }, "cls": "fmsp-win-head-col"
                    }, []),
                    ui.node("text", {
                        "text": "Kind" + if sort_key == "type" {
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
                        "text": "Date Modified" + if sort_key == "mtime" {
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
                    let turl = thumb_for(e);
                    let ep = entry_model.normalize_path(string(e["path"]));
                    let is_sel = selected_set.has(ep);
                    let row_acts = if select_mode {
                        []
                    } else {
                        build_entry_actions(e, has_remote, false)
                    };
                    rows.push(row_comp.WinDetailsRow(e, row_acts, "local_open", turl, select_mode, is_sel));
                }
                right_kids.push(ui.column(rows, {
                    "cls": "fmsp-win-list", "gap": 0
                }));
            }
        }
    }

    // 7. Quiet Status Footer
    right_kids.push(ui.row([
        ui.text(string(visible.len()) + " items · " + string(folders_n) + " folders, " + string(files_n) + " files", "caption"),
        ui.text(path, "mono"),
    ], {
        "cls": "fmsp-statusbar", "gap": 8
    }));

    // =========================================================================
    // COMBINE 2-PANE WORKSPACE + FLOATING + BUTTON + MODALS
    // =========================================================================
    let ws_kids = [];
    if sidebar_open {
        ws_kids.push(ui.button("", "sidebar_close", "ghost", {
            "cls": "fmsp-drawer-backdrop",
            "aria_label": "Close sidebar"
        }));
    }
    ws_kids.push(ui.column(left_kids, {
        "cls": if sidebar_open {
            "fmsp-sidebar fmsp-sidebar-open"
        } else {
            "fmsp-sidebar"
        },
        "gap": 10
    }));
    ws_kids.push(ui.column(right_kids, {
        "cls": "fmsp-explorer", "gap": 12
    }));
    let workspace = ui.node("column", {
        "cls": "fmsp-workspace"
    }, ws_kids);

    let page_kids = [
        workspace,
        ui.fab("＋", "quick_open", {
            "aria_label": "Create a folder or document"
        }),
    ];

    if state.get_or("quick_open", false) == true {
        page_kids.push(
            ui.sheet([ui.text("Create New", "title"), ui.text("Add to " + path, "muted"), ui.input("Name", "quick_name_field", string(state.get_or("quick_name", "")), "text", {
                "id": "quick-name-input"
            }), ui.button("New Folder", "quick_exec", "primary", {
                "arg": "folder"
            }), ui.button("New Document", "quick_exec", "secondary", {
                "arg": "file"
            }), ui.button("Cancel", "quick_close", "ghost")], {
                "onDismiss": "quick_close"
            })
        );
    }

    if state.get_or("photos_sheet_open", false) == true {
        let ep_list = state.get_list("export_paths");
        let ep_n = ep_list.len();
        page_kids.push(
            ui.sheet([
                ui.text("Save or Move to Photos Gallery", "title"),
                ui.text(string(ep_n) + " item(s) selected. Photos & videos save directly into iPhone Photos.", "muted"),
                ui.button("🖼 Move to Photos Gallery", "sel_photos_exec", "primary", {
                    "arg": "move"
                }),
                ui.button("🖼 Save Copy to Photos Gallery", "sel_photos_exec", "secondary", {
                    "arg": "copy"
                }),
                ui.button("Cancel", "sel_photos_close", "ghost"),
            ], {
                "onDismiss": "sel_photos_close"
            })
        );
    }

    if state.get_or("photos_browser_open", false) == true {
        page_kids.push(build_photos_panel());
    }

    if state.get_or("files_sheet_open", false) == true {
        let fp_list = state.get_list("export_paths");
        let fp_n = fp_list.len();
        page_kids.push(
            ui.sheet([
                ui.text("Save or Move to iPhone Files", "title"),
                ui.text("Pick any folder in Apple Files (On My iPhone / iCloud Drive) for " + string(fp_n) + " item(s).", "muted"),
                ui.button("📁 Move to iPhone Files", "sel_files_exec", "primary", {
                    "arg": "move"
                }),
                ui.button("📁 Save Copy to iPhone Files", "sel_files_exec", "secondary", {
                    "arg": "copy"
                }),
                ui.button("Cancel", "sel_files_close", "ghost"),
            ], {
                "onDismiss": "sel_files_close"
            })
        );
    }

    if state.get_or("move_picker_open", false) == true {
        let p_path = string(state.get_or("picker_path", "FMSP"));
        let p_dirs = state.get_list("picker_dirs");
        let p_loading = state.get_or("picker_loading", false) == true;
        let is_cut_mode = string(state.get_or("clip_mode", "cut")) == "cut";
        let clip_list = state.get_list("clip_paths");
        let move_cnt = if clip_list.len() > 0 {
            clip_list.len() } else {
            1
        };
        let p_title = if is_cut_mode {
            "Move " + string(move_cnt) + " item(s)"
        } else {
            "Copy " + string(move_cnt) + " item(s)"
        };
        let p_btn = if is_cut_mode {
            "Move Here" } else {
            "Copy Here"
        };
        let picker_rows = [];
        if places.len() > 0 {
            let pl_btns = [];
            for pl in places {
                pl_btns.push(ui.button(string(pl["icon"]) + " " + string(pl["label"]), "picker_goto", "secondary", {
                    "arg": string(pl["path"]), "cls": "fmsp-pill"
                }));
            }
            picker_rows.push(ui.row(pl_btns, {
                "cls": "fmsp-picker-places", "gap": 6
            }));
        }
        if p_loading {
            picker_rows.push(ui.spinner(20, "Loading folders…"));
        } elif p_dirs.len() == 0 {
            picker_rows.push(ui.text("No subfolders here — tap " + p_btn + " or create a new folder below.", "muted"));
        } else {
            for d in p_dirs {
                let dname = string(d["name"]);
                let dpath = string(d["path"]);
                picker_rows.push(ui.button("📁 " + dname, "picker_goto", "ghost", {
                    "arg": dpath, "cls": "fmsp-picker-folder"
                }));
            }
        }
        page_kids.push(
            ui.sheet([
                ui.row([
                    ui.column([
                        ui.text(p_title, "title"),
                        ui.text("Destination: " + p_path, "mono"),
                    ], {
                        "gap": 2
                    }),
                    ui.flex_spacer(),
                    ui.iconbutton("⬆", "picker_up", "surface", {
                        "aria_label": "Parent folder"
                    }),
                ], {
                    "gap": 8
                }),
                ui.column(picker_rows, {
                    "cls": "fmsp-picker-list", "gap": 4
                }),
                ui.form([
                    ui.row([
                        ui.input("New folder name", "picker_mkdir_field", string(state.get_or("picker_mkdir_name", "")), "text", {
                            "id": "picker-mkdir-input", "flex": 1
                        }),
                        ui.button("+ Folder", "picker_mkdir_exec", "secondary", {
                            "cls": "fmsp-pill"
                        }),
                    ], {
                        "gap": 6
                    }),
                ], "picker_mkdir_exec"),
                ui.row([
                    ui.button(p_btn, "picker_exec", "primary"),
                    ui.button("Cancel", "picker_close", "ghost"),
                ], {
                    "gap": 8
                }),
            ], {
                "onDismiss": "picker_close"
            })
        );
    }

    if state.get_or("confirm_bulk_delete", false) == true and selected_paths.len() > 0 {
        page_kids.push(
            ui.confirm(
                "Delete " + string(selected_paths.len()) + " item(s)?",
                "All selected files and folders will be permanently removed.",
                "sel_delete_confirm",
                "sel_delete_cancel",
                "Delete All",
                "Cancel"
            )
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
            "Kind: " + string(props_item["type"]) + " · Size: " + string(props_item["size_label"]) + " · Modified: " + string(props_item["modified_label"]),
            [
                ui.text(string(props_item["path"]), "mono"),
                ui.row([
                    ui.button("Open Externally", "local_open_system", "primary", {
                        "arg": string(props_item["path"])
                    }),
                    ui.button("Done", "local_props_close", "secondary"),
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

fn side_head(t: string) -> map {
    return ui.node("text", {
        "text": t, "cls": "fmsp-side-head"
    }, []);
}

fn side_item(icon: string, label: string, count: string, event: string, arg: string, active: bool) -> map {
    let kids = [
        ui.text(icon, "body"),
        ui.node("text", {
            "text": label, "cls": "fmsp-place-label"
        }, []),
    ];
    if count != "" {
        kids.push(ui.node("text", {
            "text": count, "cls": "fmsp-place-count"
        }, []));
    }
    let props = {
        "cls": if active {
            "fmsp-place-row fmsp-place-active" } else {
            "fmsp-place-row"
        },
        "gap": 10,
        "onTap": event,
        "role": "button",
        "tabindex": "0",
        "aria_label": label
    };
    if arg != "" {
        props["arg"] = arg;
    }
    return ui.row(kids, props);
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
    if not is_d {
        let cat = entry_model.media_category(string(e["name"]), false);
        if cat == "image" or cat == "video" {
            acts.push({
                "icon": "🖼", "event": "sel_photos_single", "arg": ep, "variant": "ghost", "label": "Copy to Photos Gallery"
            });
        }
    }
    if not compact {
        acts.push({
            "icon": "📋", "event": "local_copy_clip", "arg": ep, "variant": "ghost", "label": "Copy", "cls": "fmsp-act-desktop"
        });
        acts.push({
            "icon": "✂️", "event": "local_cut_clip", "arg": ep, "variant": "ghost", "label": "Cut", "cls": "fmsp-act-desktop"
        });
        if not is_d and name.ends_with(".zip") {
            acts.push({
                "icon": "📦", "event": "local_unzip", "arg": ep, "variant": "ghost", "label": "Extract zip", "cls": "fmsp-act-desktop"
            });
        } else if not is_d {
            acts.push({
                "icon": "🗜", "event": "local_zip", "arg": ep, "variant": "ghost", "label": "Compress to zip", "cls": "fmsp-act-desktop"
            });
        }
        acts.push({
            "icon": "ℹ️", "event": "local_props_open", "arg": ep, "variant": "ghost", "label": "Info", "cls": "fmsp-act-desktop"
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
    let head_btns = [];
    if vkind == "image" or vkind == "video" {
        head_btns.push(ui.button("🖼 Copy to Photos", "sel_photos_single", "primary", {
            "arg": vpath, "cls": "fmsp-pill fmsp-pill-active"
        }));
    }
    head_btns.push(ui.button("📂 Move", "sel_move_single", "secondary", {
        "arg": vpath, "cls": "fmsp-pill"
    }));
    head_btns.push(ui.button("Open Externally", "local_open_system", "secondary", {
        "arg": vpath, "cls": "fmsp-pill"
    }));
    head_btns.push(ui.button("Done", "viewer_close", "ghost", {
        "cls": "fmsp-pill"
    }));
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
                ui.button("Edit", "viewer_toggle_mode", "primary"),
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
                    ui.button("Preview", "viewer_toggle_mode", "secondary"),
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
    } else if vkind == "video" {
        let murl = string(state.get_or("viewer_media_url", ""));
        let fallback_kids = [];
        if murl != "" {
            fallback_kids.push(ui.html(
                "<video class=\"fmsp-viewer-video\" controls playsinline preload=\"metadata\" src=\"" + murl + "\"></video>"
            ));
        } else {
            fallback_kids.push(ui.text("Loading video player…", "muted"));
        }
        kids.push(ui.column(fallback_kids, {
            "id": "fmsp-media-host", "cls": "fmsp-media-host", "gap": 8
        }));
    } else if vkind == "audio" {
        let murl = string(state.get_or("viewer_media_url", ""));
        let audio_host_kids = [];
        if murl != "" {
            audio_host_kids.push(ui.html(
                "<audio class=\"fmsp-viewer-audio\" controls preload=\"metadata\" src=\"" + murl + "\"></audio>"
            ));
        } else {
            audio_host_kids.push(ui.text("Loading audio player…", "muted"));
        }
        kids.push(ui.card([
            ui.row([
                ui.node("span", {
                    "cls": "fmsp-icon-tile fmsp-media", "role": "img", "aria_label": "Audio"
                }, [ui.text("🎵", "body")]),
                ui.column([
                    ui.text(vname, "title"),
                    ui.text(meta, "caption"),
                ], {
                    "gap": 2
                }),
            ], {
                "gap": 12
            }),
            ui.column(audio_host_kids, {
                "id": "fmsp-media-host", "cls": "fmsp-media-host", "gap": 6
            }),
        ], {
            "cls": "fmsp-audio-card", "padding": 14
        }));
    } else if vkind == "pdf" {
        kids.push(ui.column([
            ui.text("Loading PDF document…", "muted"),
        ], {
            "id": "fmsp-media-host", "cls": "fmsp-media-host", "gap": 8
        }));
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
        kids.push(ui.text("Tap \"Open Externally\" to view this document in your system app.", "muted"));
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

fn thumb_for(e: map) -> string {
    if e.has("thumb_src") {
        return string(e["thumb_src"]);
    }
    return "";
}

fn is_picked(sel: list, id: string) -> bool {
    for s in sel {
        if string(s) == id {
            return true;
        }
    }
    return false;
}

fn fmt_video_dur(sec: int) -> string {
    if sec <= 0 {
        return "";
    }
    let m = sec / 60;
    let s = sec - (m * 60);
    let ss = if s < 10 {
        "0" + string(s) } else {
        string(s)
    };
    return string(m) + ":" + ss;
}

// Full Photos library browser: album chips, thumbnail grid with multi-select,
// pagination, and Copy / Move into the current FMSP folder.
fn build_photos_panel() -> map {
    let albums = state.get_list("photos_albums");
    let items = state.get_list("photos_items");
    let sel = state.get_list("photos_selected");
    let cur_album = string(state.get_or("photos_album", "recent"));
    let loading = state.get_or("photos_loading", false) == true;
    let loading_more = state.get_or("photos_loading_more", false) == true;
    let importing = state.get_or("photos_importing", false) == true;
    let has_more = state.get_or("photos_has_more", false) == true;
    let total = int(state.get_or("photos_total", items.len()));
    let sel_n = sel.len();

    let chips = [];
    for a in albums {
        let aid = string(a["id"]);
        let active = aid == cur_album;
        chips.push(ui.button(
            string(a["title"]) + " (" + string(a["count"]) + ")",
            "photos_pick_album",
            if active {
                "primary" } else {
                "secondary"
            },
            {
                "arg": aid,
                "cls": if active {
                    "fmsp-pill fmsp-pill-active fmsp-photo-chip" } else {
                    "fmsp-pill fmsp-photo-chip"
                },
            }
        ));
    }

    let cells = [];
    for it in items {
        let id = string(it["id"]);
        let picked = is_picked(sel, id);
        let is_video = string(it["kind"]) == "video";
        let dur = if it.has("duration") {
            int(it["duration"]) } else {
            0
        };
        let src = string(it["thumb_src"]);
        let cell_kids = [];
        if src != "" {
            cell_kids.push(ui.image(src, {
                "cls": "fmsp-photo-img", "alt": "Photo"
            }));
        } else {
            cell_kids.push(ui.text(if is_video {
                "🎬" } else {
                "🖼"
            }, "body"));
        }
        if is_video {
            let dtxt = fmt_video_dur(dur);
            let vlbl = if dtxt != "" {
                "▶ " + dtxt } else {
                "▶"
            };
            cell_kids.push(ui.node("span", {
                "cls": "fmsp-photo-vid"
            }, [ui.text(vlbl, "caption")]));
        }
        cell_kids.push(ui.node("span", {
            "cls": if picked {
                "fmsp-photo-chk fmsp-photo-chk-on" } else {
                "fmsp-photo-chk"
            }
        }, [ui.text(if picked {
            "✓" } else {
            ""
        }, "caption")]));
        cells.push(ui.card(cell_kids, {
            "onTap": "photos_toggle",
            "arg": id,
            "cls": if picked {
                "fmsp-photo-cell fmsp-photo-picked" } else {
                "fmsp-photo-cell"
            },
        }));
    }

    let body = [];
    if loading {
        body.push(ui.spinner(20, "Loading your Photos library…"));
    } else if items.len() == 0 {
        body.push(ui.text("No photos or videos in this album.", "muted"));
    } else {
        body.push(ui.column(cells, {
            "cls": "fmsp-photo-grid", "gap": 4
        }));
        if has_more {
            if loading_more {
                body.push(ui.spinner(18, "Loading more photos…"));
            } else {
                body.push(ui.button(
                    "Load More (" + string(items.len()) + " of " + string(total) + ")",
                    "photos_load_more",
                    "secondary",
                    {
                        "cls": "fmsp-pill"
                    }
                ));
            }
        }
    }

    let dest = string(state.get_or("local_path", "FMSP"));
    let sel_bar = ui.row([
        ui.text(string(sel_n) + " selected · " + string(total) + " total", "caption"),
        ui.flex_spacer(),
        ui.button("Select All", "photos_select_all", "ghost", {
            "cls": "fmsp-pill"
        }),
        ui.button("Clear", "photos_clear_sel", "ghost", {
            "cls": "fmsp-pill"
        }),
    ], {
        "gap": 6
    });

    let copy_lbl = if sel_n > 0 {
        "📋 Copy (" + string(sel_n) + ") to Files"
    } else {
        "📋 Copy to Files"
    };
    let move_lbl = if sel_n > 0 {
        "📂 Move (" + string(sel_n) + ") to Files"
    } else {
        "📂 Move to Files"
    };

    let footer = if importing {
        ui.spinner(20, "Importing selected items to " + dest + "…")
    } else {
        ui.row([
            ui.button(copy_lbl, "photos_import", "primary", {
                "arg": "copy"
            }),
            ui.button(move_lbl, "photos_import", "secondary", {
                "arg": "move"
            }),
        ], {
            "cls": "fmsp-photo-footer", "gap": 8
        })
    };

    let head_right = [];
    if sel_n > 0 and not importing {
        head_right.push(ui.button("📋 Copy (" + string(sel_n) + ")", "photos_import", "primary", {
            "arg": "copy", "cls": "fmsp-pill fmsp-pill-active"
        }));
    }
    head_right.push(ui.button("Done", "photos_close", "ghost"));

    return ui.sheet([
        ui.row([
            ui.column([
                ui.text("iPhone Photos", "title"),
                ui.text("Destination: " + dest, "mono"),
            ], {
                "cls": "grow"
            }),
            ui.row(head_right, {
                "gap": 6
            }),
        ], {
            "gap": 8
        }),
        ui.row(chips, {
            "cls": "fmsp-photo-albums", "gap": 6
        }),
        sel_bar,
        ui.column(body, {
            "cls": "fmsp-photo-body", "gap": 8
        }),
        footer,
    ], {
        "onDismiss": "photos_close"
    });
}

fn search_row(placeholder: string, event: string, value: string) -> map {
    return ui.row([ui.text("🔍", "caption"), ui.input(placeholder, event, value, "search", {
        "aria_label": placeholder
    })], {
        "cls": "fmsp-search",
        "gap": 6
    });
}
