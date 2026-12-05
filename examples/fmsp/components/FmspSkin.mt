// workspace/fmsp/components/FmspSkin.mt
// Shared Documents-inspired skin for every FMSP screen.
// Call apply() once after the GUI bridge is installed and before App runs.

import "studio/Theme" as Theme;
import "studio/Bridge" as Bridge;

fn skin_styles() -> string {
    return r"#spid3r-root{--fmsp-canvas:#F9F9FF;--fmsp-surface:#FFFFFF;--fmsp-surface-low:#F2F3FB;--fmsp-surface-mid:#ECEDF6;--fmsp-surface-high:#E6E8F0;--fmsp-text:#191C21;--fmsp-text-muted:#414752;--fmsp-border:#C1C6D4;--fmsp-primary:#004E99;--fmsp-primary-container:#0A66C2;--fmsp-coral:#AB3600;--fmsp-coral-bright:#FF6E38;--fmsp-success:#15803D;--fmsp-danger:#BA1A1A;--fmsp-folder:#D97706;--fmsp-folder-tint:#FEF3C7;--fmsp-pdf:#DC2626;--fmsp-pdf-tint:#FEE2E2;--fmsp-sheet:#059669;--fmsp-sheet-tint:#D1FAE5;--fmsp-archive:#7C3AED;--fmsp-archive-tint:#EDE9FE;width:100%;max-width:448px;margin:0 auto;background:var(--fmsp-canvas);color:var(--fmsp-text);position:relative;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,'Helvetica Neue',Arial,sans-serif;}
#spid3r-root .page{width:100%;max-width:448px;margin:0 auto;padding:20px 16px calc(96px + env(safe-area-inset-bottom));gap:20px;background:var(--fmsp-canvas);}
#spid3r-root .page.has-nav{padding-top:16px;}
#spid3r-root .page.flush{padding:0 0 calc(96px + env(safe-area-inset-bottom));}
#spid3r-root .navbar{width:100%;max-width:448px;margin:0 auto;padding:16px 16px 12px;gap:12px;background:var(--fmsp-canvas);border-bottom:1px solid var(--fmsp-border);}
#spid3r-root .navbar-title{font-size:28px;line-height:34px;font-weight:700;letter-spacing:-.4px;}
#spid3r-root .navbar-actions{gap:8px;}
#spid3r-root .nav-back{width:36px;height:36px;background:var(--fmsp-surface-low);}
#spid3r-root .fmsp-header{width:100%;max-width:448px;margin:0 auto;display:flex;flex-direction:column;gap:12px;padding:16px 16px 12px;background:var(--fmsp-canvas);border-bottom:1px solid var(--fmsp-border);position:sticky;top:0;z-index:20;}
#spid3r-root .fmsp-header-row,#spid3r-root .fmsp-title-row{display:flex;align-items:center;justify-content:space-between;gap:8px;min-width:0;}
#spid3r-root .fmsp-brand{display:flex;align-items:center;gap:8px;min-width:0;}
#spid3r-root .fmsp-brand-tile{display:inline-flex;align-items:center;justify-content:center;width:32px;height:32px;flex:none;border-radius:12px;background:var(--fmsp-coral);color:#fff;font-size:18px;line-height:1;}
#spid3r-root .fmsp-title{min-width:0;font-size:28px;line-height:34px;font-weight:700;letter-spacing:-.4px;color:var(--fmsp-text);}
#spid3r-root .fmsp-header-actions,#spid3r-root .fmsp-row-actions{display:flex;align-items:center;gap:4px;flex:none;}
#spid3r-root .fmsp-search{display:flex;align-items:center;gap:8px;width:100%;min-height:44px;padding:8px 12px;border:1px solid var(--fmsp-border);border-radius:16px;background:var(--fmsp-surface-low);color:var(--fmsp-text-muted);transition:border-color .1s ease-out,background-color .1s ease-out;}
#spid3r-root .fmsp-search:focus-within{border-color:var(--fmsp-primary);background:var(--fmsp-surface);}
#spid3r-root .fmsp-search-icon{font-size:18px;line-height:1;flex:none;}
#spid3r-root .fmsp-search .field,#spid3r-root .fmsp-search-input{flex:1;min-width:0;width:auto;min-height:28px;height:28px;padding:0;border:0;border-radius:0;background:transparent;box-shadow:none;font-size:14px;line-height:20px;color:var(--fmsp-text);}
#spid3r-root .fmsp-search .field::placeholder,#spid3r-root .fmsp-search-input::placeholder{color:var(--fmsp-text-muted);}
#spid3r-root .fmsp-search .field:focus,#spid3r-root .fmsp-search-input:focus{border:0;}
#spid3r-root .fmsp-section{display:flex;flex-direction:column;gap:12px;min-width:0;}
#spid3r-root .fmsp-section-head{display:flex;align-items:center;justify-content:space-between;gap:8px;}
#spid3r-root .fmsp-section-title{font-size:20px;line-height:26px;font-weight:600;letter-spacing:-.2px;color:var(--fmsp-text);}
#spid3r-root .fmsp-section-meta{font-size:12px;line-height:16px;font-weight:600;letter-spacing:.2px;color:var(--fmsp-text-muted);font-variant-numeric:tabular-nums;}
#spid3r-root .fmsp-link{color:var(--fmsp-primary);font-size:12px;line-height:16px;font-weight:600;letter-spacing:.2px;}
#spid3r-root .card,#spid3r-root .fmsp-card{background:var(--fmsp-surface);border:1px solid var(--fmsp-border);border-radius:16px;padding:12px;box-shadow:none;gap:8px;}
#spid3r-root .fmsp-card-interactive{cursor:pointer;transition:background-color .1s ease-out,transform .1s ease-out;}
#spid3r-root .fmsp-card-interactive:hover{background:var(--fmsp-surface-low);}
#spid3r-root .fmsp-card-interactive:active{transform:scale(.985);}
#spid3r-root .grid,#spid3r-root .fmsp-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px;min-width:0;}
#spid3r-root .fmsp-grid-four{grid-template-columns:repeat(4,minmax(0,1fr));}
#spid3r-root .row{align-items:center;}
#spid3r-root .title{font-size:17px;line-height:22px;font-weight:600;letter-spacing:-.1px;}
#spid3r-root .subtitle{font-size:20px;line-height:26px;font-weight:600;letter-spacing:-.2px;}
#spid3r-root .body{font-size:14px;line-height:20px;}
#spid3r-root .caption,#spid3r-root .muted{font-size:12px;line-height:16px;color:var(--fmsp-text-muted);}
#spid3r-root .mono{font-family:ui-monospace,'Cascadia Mono',Menlo,Consolas,monospace;font-size:12px;line-height:16px;font-variant-numeric:tabular-nums;}
#spid3r-root .field{min-height:44px;padding:10px 12px;border:1px solid var(--fmsp-border);border-radius:12px;background:var(--fmsp-surface);font-size:14px;line-height:20px;}
#spid3r-root .field:focus{border-color:var(--fmsp-primary);}
#spid3r-root .btn{min-height:40px;padding:8px 16px;border-radius:999px;font-size:14px;line-height:20px;font-weight:600;transition:transform .1s ease-out,background-color .1s ease-out;}
#spid3r-root .btn.primary,#spid3r-root .iconbtn.primary{background:var(--fmsp-primary);color:#fff;}
#spid3r-root .btn.secondary{background:var(--fmsp-surface-low);color:var(--fmsp-primary);}
#spid3r-root .btn.ghost{color:var(--fmsp-primary);}
#spid3r-root .btn.danger{background:var(--fmsp-danger);color:#fff;}
#spid3r-root .iconbtn{width:36px;height:36px;flex:none;font-size:18px;background:transparent;color:var(--fmsp-text-muted);}
#spid3r-root .iconbtn.surface{background:var(--fmsp-surface-low);color:var(--fmsp-text);}
#spid3r-root .fmsp-icon-tile{display:inline-flex;align-items:center;justify-content:center;width:40px;height:40px;flex:none;border-radius:12px;font-size:20px;line-height:1;background:var(--fmsp-surface-mid);color:var(--fmsp-primary);}
#spid3r-root .fmsp-icon-tile>*{font-size:inherit;line-height:inherit;color:inherit;}
#spid3r-root .fmsp-icon-tile.fmsp-folder{background:var(--fmsp-folder-tint);color:var(--fmsp-folder);}
#spid3r-root .fmsp-icon-tile.fmsp-pdf{background:var(--fmsp-pdf-tint);color:var(--fmsp-pdf);}
#spid3r-root .fmsp-icon-tile.fmsp-sheet{background:var(--fmsp-sheet-tint);color:var(--fmsp-sheet);}
#spid3r-root .fmsp-icon-tile.fmsp-archive{background:var(--fmsp-archive-tint);color:var(--fmsp-archive);}
#spid3r-root .tile,#spid3r-root .fmsp-row{display:flex;align-items:center;gap:12px;min-width:0;padding:12px;background:transparent;border:0;border-radius:0;}
#spid3r-root .tile.pressable,#spid3r-root .fmsp-row[role='button']{cursor:pointer;}
#spid3r-root .tile.pressable:hover,#spid3r-root .fmsp-row[role='button']:hover{background:var(--fmsp-surface-low);}
#spid3r-root .tile-main,#spid3r-root .fmsp-row-main{flex:1;display:flex;flex-direction:column;gap:2px;min-width:0;}
#spid3r-root .tile-title,#spid3r-root .fmsp-row-title{font-size:14px;line-height:20px;font-weight:600;color:var(--fmsp-text);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;}
#spid3r-root .tile-sub,#spid3r-root .fmsp-row-meta{font-size:12px;line-height:16px;color:var(--fmsp-text-muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-variant-numeric:tabular-nums;}
#spid3r-root .fmsp-status{display:inline-flex;align-items:center;width:fit-content;flex:none;padding:2px 8px;border-radius:999px;background:var(--fmsp-primary);color:#fff;font-size:12px;line-height:16px;font-weight:600;letter-spacing:.2px;}
#spid3r-root .fmsp-status.fmsp-status-ready{background:var(--fmsp-surface-low);color:var(--fmsp-text-muted);}
#spid3r-root .badge{padding:3px 10px;border-radius:999px;font-size:12px;line-height:16px;font-weight:600;}
#spid3r-root .divider{height:1px;margin:0;background:var(--fmsp-border);}
#spid3r-root .fab,#spid3r-root .fmsp-fab{position:fixed;left:auto;right:max(18px,calc((100% - 448px) / 2 + 18px));bottom:calc(88px + env(safe-area-inset-bottom));width:56px;height:56px;border-radius:50%;background:var(--fmsp-coral);color:#fff;font-size:28px;box-shadow:0 8px 24px rgba(25,28,33,.2);z-index:30;transition:transform .1s ease-out,background-color .1s ease-out;}
#spid3r-root .fab:hover,#spid3r-root .fmsp-fab:hover{background:var(--fmsp-coral-bright);transform:scale(1.04);}
#spid3r-root .tabbar{width:100%;max-width:448px;margin:0 auto;padding:8px 16px calc(8px + env(safe-area-inset-bottom));background:var(--fmsp-surface);border-top:1px solid var(--fmsp-border);}
#spid3r-root .tab{gap:4px;padding:4px 0;font-size:12px;line-height:16px;font-weight:600;letter-spacing:.2px;}
#spid3r-root .tab .icon{font-size:22px;line-height:24px;}
#spid3r-root .tab.active{color:var(--fmsp-primary);}
#spid3r-root .segmented{padding:4px;border:1px solid var(--fmsp-border);border-radius:12px;background:var(--fmsp-surface-mid);gap:4px;}
#spid3r-root .seg-btn{min-height:32px;border-radius:8px;font-size:14px;line-height:20px;font-weight:600;}
#spid3r-root .seg-btn.active{background:var(--fmsp-surface);box-shadow:0 1px 3px rgba(25,28,33,.12);}
#spid3r-root .progress{height:8px;border-radius:999px;background:var(--fmsp-surface-mid);}
#spid3r-root .progress .fill{background:var(--fmsp-coral-bright);border-radius:999px;}
#spid3r-root .dialog-wrap{padding:20px;background:rgba(16,19,25,.48);}
#spid3r-root .dialog,#spid3r-root .fmsp-dialog{width:100%;max-width:416px;max-height:calc(100% - 40px);overflow-y:auto;padding:20px;border:1px solid var(--fmsp-border);border-radius:22px;background:var(--fmsp-surface);box-shadow:0 20px 48px rgba(25,28,33,.24);gap:12px;}
#spid3r-root .dialog-title{font-size:20px;line-height:26px;font-weight:600;letter-spacing:-.2px;color:var(--fmsp-text);}
#spid3r-root .dialog-body{font-size:14px;line-height:20px;color:var(--fmsp-text-muted);}
#spid3r-root .dialog-actions{display:flex;flex-direction:column;align-items:stretch;gap:8px;margin-top:4px;}
#spid3r-root .dialog-actions>.row{flex-wrap:wrap;}
#spid3r-root .sheet-wrap{background:rgba(16,19,25,.48);}
#spid3r-root .sheet,#spid3r-root .fmsp-sheet{width:100%;max-width:448px;margin:0 auto;padding:20px 16px calc(24px + env(safe-area-inset-bottom));border:1px solid var(--fmsp-border);border-bottom:0;border-radius:22px 22px 0 0;background:var(--fmsp-surface);box-shadow:0 -12px 32px rgba(25,28,33,.16);gap:12px;}
#spid3r-root .toast,#spid3r-root .fmsp-toast{left:50%;right:auto;bottom:calc(88px + env(safe-area-inset-bottom));width:calc(100% - 32px);max-width:416px;transform:translateX(-50%);padding:12px 16px;border-radius:12px;background:var(--fmsp-text);font-size:14px;line-height:20px;box-shadow:0 10px 26px rgba(25,28,33,.2);}
#spid3r-root .toast.info{background:var(--fmsp-primary);}
#spid3r-root .toast.success{background:var(--fmsp-success);}
#spid3r-root .toast.danger{background:var(--fmsp-danger);}
#spid3r-root .empty{padding:32px 16px;color:var(--fmsp-text-muted);}
#spid3r-root .empty .big{font-size:36px;line-height:1;}
#spid3r-root :focus-visible{outline:2px solid var(--fmsp-primary);outline-offset:2px;}
#spid3r-root .fmsp-workspace{display:flex;flex-direction:column;gap:16px;width:100%;min-width:0;}
#spid3r-root .fmsp-sidebar{display:flex;flex-direction:column;gap:14px;min-width:0;}
#spid3r-root .fmsp-explorer{display:flex;flex-direction:column;gap:12px;min-width:0;background:var(--fmsp-surface);border:1px solid var(--fmsp-border);border-radius:16px;padding:14px;}
#spid3r-root .fmsp-nav-strip{display:flex;align-items:center;gap:6px;flex-wrap:wrap;min-width:0;}
#spid3r-root .fmsp-breadcrumbs{flex:1;min-width:160px;display:flex;align-items:center;gap:2px;overflow-x:auto;padding:4px 8px;border:1px solid var(--fmsp-border);border-radius:10px;background:var(--fmsp-surface-low);}
#spid3r-root .fmsp-crumb{padding:4px 8px;min-height:28px;border-radius:6px;font-size:13px;font-weight:600;color:var(--fmsp-text);background:transparent;white-space:nowrap;}
#spid3r-root .fmsp-crumb:hover{background:var(--fmsp-surface);color:var(--fmsp-primary);}
#spid3r-root .fmsp-crumb-sep{color:var(--fmsp-text-muted);font-size:12px;padding:0 2px;user-select:none;}
#spid3r-root .fmsp-toolbar{display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap;padding-bottom:8px;border-bottom:1px solid var(--fmsp-border);}
#spid3r-root .fmsp-toolbar-group{display:flex;align-items:center;gap:6px;flex-wrap:wrap;}
#spid3r-root .fmsp-pill{min-height:30px;padding:4px 10px;border-radius:8px;font-size:12px;font-weight:600;background:var(--fmsp-surface-low);color:var(--fmsp-text);border:1px solid transparent;}
#spid3r-root .fmsp-pill:hover{border-color:var(--fmsp-primary);color:var(--fmsp-primary);}
#spid3r-root .fmsp-pill-active{background:var(--fmsp-primary);color:#fff;}
#spid3r-root .fmsp-pill-active:hover{color:#fff;}
#spid3r-root .fmsp-details-head{display:none;}
#spid3r-root .fmsp-win-list{display:flex;flex-direction:column;min-width:0;}
#spid3r-root .fmsp-win-row{display:flex;align-items:center;gap:8px;padding:8px;border-radius:10px;min-width:0;transition:background-color .1s ease-out;}
#spid3r-root .fmsp-win-row:hover{background:var(--fmsp-surface-low);}
#spid3r-root .fmsp-win-cell-name{flex:1;min-width:0;cursor:pointer;display:flex;align-items:center;gap:10px;}
#spid3r-root .fmsp-win-name-col{flex:1;min-width:0;}
#spid3r-root .fmsp-win-name{font-size:14px;line-height:20px;font-weight:600;color:var(--fmsp-text);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;}
#spid3r-root .fmsp-win-sub-mobile{font-size:12px;line-height:16px;color:var(--fmsp-text-muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;}
#spid3r-root .fmsp-win-col{display:none;font-size:12.5px;line-height:18px;color:var(--fmsp-text-muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-variant-numeric:tabular-nums;}
#spid3r-root .fmsp-icon-sm{width:34px;height:34px;border-radius:9px;font-size:17px;}
#spid3r-root .fmsp-icon-lg{width:52px;height:52px;border-radius:14px;font-size:26px;}
#spid3r-root .fmsp-win-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(144px,1fr));gap:10px;min-width:0;}
#spid3r-root .fmsp-win-tile{display:flex;flex-direction:column;justify-content:space-between;gap:8px;border:1px solid var(--fmsp-border);border-radius:14px;background:var(--fmsp-surface);transition:background-color .1s ease-out,border-color .1s ease-out;}
#spid3r-root .fmsp-win-tile:hover{background:var(--fmsp-surface-low);border-color:var(--fmsp-primary);}
#spid3r-root .fmsp-tile-hit{display:flex;flex-direction:column;align-items:center;text-align:center;cursor:pointer;padding:6px 4px;min-width:0;}
#spid3r-root .fmsp-tile-name{font-size:13px;line-height:18px;font-weight:600;color:var(--fmsp-text);width:100%;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;}
#spid3r-root .fmsp-tile-sub{font-size:11.5px;line-height:15px;color:var(--fmsp-text-muted);font-variant-numeric:tabular-nums;}
#spid3r-root .fmsp-tile-actions{justify-content:center;border-top:1px solid var(--fmsp-surface-high);padding-top:4px;}
#spid3r-root .fmsp-place-row{display:flex;align-items:center;gap:10px;padding:7px 10px;border-radius:10px;cursor:pointer;min-width:0;transition:background-color .1s ease-out;}
#spid3r-root .fmsp-place-row:hover{background:var(--fmsp-surface-low);}
#spid3r-root .fmsp-place-active{background:var(--fmsp-surface-mid);color:var(--fmsp-primary);font-weight:700;}
#spid3r-root .fmsp-place-label{flex:1;min-width:0;font-size:13.5px;line-height:18px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;}
#spid3r-root .fmsp-viewer{display:flex;flex-direction:column;gap:10px;padding:14px;border:1px solid var(--fmsp-border);border-radius:14px;background:var(--fmsp-surface-low);}
#spid3r-root .fmsp-viewer-img{max-width:100%;max-height:420px;object-fit:contain;border-radius:10px;background:var(--fmsp-surface);border:1px solid var(--fmsp-border);}
#spid3r-root .fmsp-viewer-pre{margin:0;padding:12px;border-radius:10px;background:var(--fmsp-surface);border:1px solid var(--fmsp-border);font-family:ui-monospace,'Cascadia Mono',Menlo,Consolas,monospace;font-size:12.5px;line-height:18px;white-space:pre-wrap;word-break:break-word;max-height:360px;overflow-y:auto;}
#spid3r-root .fmsp-statusbar{display:flex;align-items:center;justify-content:space-between;gap:8px;padding-top:8px;border-top:1px solid var(--fmsp-surface-high);font-size:12px;color:var(--fmsp-text-muted);font-variant-numeric:tabular-nums;}
@media (min-width:860px){#spid3r-root{max-width:1360px;}#spid3r-root .page{max-width:1360px;padding:20px 24px calc(92px + env(safe-area-inset-bottom));}#spid3r-root .navbar,#spid3r-root .tabbar{max-width:1360px;}#spid3r-root .fab,#spid3r-root .fmsp-fab{right:max(24px,calc((100% - 1360px) / 2 + 24px));}#spid3r-root .fmsp-workspace{display:grid;grid-template-columns:340px minmax(0,1fr);gap:20px;align-items:start;}#spid3r-root .fmsp-sidebar{position:sticky;top:16px;}#spid3r-root .fmsp-explorer{min-height:calc(100vh - 150px);padding:16px 18px;}#spid3r-root .fmsp-details-head{display:grid;grid-template-columns:minmax(0,1fr) 120px 84px 132px 188px;gap:8px;align-items:center;padding:4px 8px 6px;border-bottom:1px solid var(--fmsp-border);font-size:11.5px;font-weight:700;text-transform:uppercase;letter-spacing:.4px;color:var(--fmsp-text-muted);}#spid3r-root .fmsp-win-row{display:grid;grid-template-columns:minmax(0,1fr) 120px 84px 132px 188px;gap:8px;align-items:center;}#spid3r-root .fmsp-win-col{display:block;}#spid3r-root .fmsp-win-col-size{text-align:right;}#spid3r-root .fmsp-win-col-acts{justify-content:flex-end;}#spid3r-root .fmsp-win-sub-mobile{display:none;}}
@media (max-width:380px){#spid3r-root .page{padding-left:12px;padding-right:12px;gap:16px;}#spid3r-root .navbar,#spid3r-root .fmsp-header{padding-left:12px;padding-right:12px;}#spid3r-root .fmsp-title,#spid3r-root .navbar-title{font-size:26px;line-height:32px;}#spid3r-root .grid,#spid3r-root .fmsp-grid{gap:8px;}#spid3r-root .card,#spid3r-root .fmsp-card{padding:10px;}#spid3r-root .tile,#spid3r-root .fmsp-row{padding:10px;gap:8px;}#spid3r-root .fmsp-icon-tile{width:36px;height:36px;border-radius:10px;font-size:18px;}}
@media (prefers-reduced-motion:reduce){#spid3r-root *,#spid3r-root *::before,#spid3r-root *::after{animation-duration:.01ms!important;animation-iteration-count:1!important;transition-duration:.01ms!important;scroll-behavior:auto!important;}}";
}

fn inject_skin() {
    let css = skin_styles();
    let script = r"(function(){var id='fmsp-shared-skin';var style=document.getElementById(id);if(!style){style=document.createElement('style');style.id=id;document.head.appendChild(style);}style.textContent=`" + css + r"`;})();";
    Bridge.eval(script);
}

/// Apply reference tokens and install the shared stylesheet exactly once.
/// Safe to call repeatedly: the style element is updated, never duplicated.
public fn apply() {
    Theme.custom({
        "mode": "light",
        "primary": "#004E99",
        "on_primary": "#FFFFFF",
        "secondary": "#AB3600",
        "accent": "#FF6E38",
        "danger": "#BA1A1A",
        "success": "#15803D",
        "bg": "#F9F9FF",
        "surface": "#FFFFFF",
        "surface2": "#F2F3FB",
        "text": "#191C21",
        "text2": "#414752",
        "border": "#C1C6D4",
        "nav_bg": "#F9F9FF",
        "radius": "16",
        "radius_sm": "12",
        "font": "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif",
        "mono": "ui-monospace, 'Cascadia Mono', Menlo, Consolas, monospace"
    });
    inject_skin();
}
