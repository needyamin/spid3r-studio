# Spid3r Studio (AppStudio)

**One `.mt` Codebase. Six Native & Web Platforms. Zero Runtime Dependencies for Built Apps.**

**Spid3r Studio (v1.5.0)** is a cross-platform declarative UI framework, scope-aware bundler (`FlatKit`), CLI driver, and **MVC Desktop Control Panel** built natively in [Spid3r v1.5.0](https://github.com/needyamin/spid3r). Build, preview, and package applications for **Web / Mobile PWA**, **Windows**, **macOS**, **Linux**, **Android**, and **iOS** from a single `.mt` codebase — including building, signing, and USB-installing iOS `.ipa` packages on physical iPhones without a Mac via `xtool`.

<img width="1204" height="711" alt="appstudio" src="https://github.com/user-attachments/assets/87fa5431-b479-4e41-bdfe-fddb4a5dba0c" />

<img width="1592" height="875" alt="screenshot-20261201-010816" src="https://github.com/user-attachments/assets/db2945fe-b93d-4843-8ef1-094af199c2db" />

---

## Platform Capability Matrix

| Capability | Web / PWA | Android | iOS | Desktop (Win / macOS / Linux) |
| :--- | :---: | :---: | :---: | :---: |
| Declarative UI, theming, i18n/RTL & keyed DOM morph | Yes | Yes | Yes | Yes |
| Offline launch | Service Worker | Bundled | Bundled | Standalone binary |
| Hardware back navigation | History / `__studioBack` | Yes (`OnBackPressedCallback`) | Native bridge | Native window |
| Persistent local storage | IndexedDB + `localStorage` | WebView private storage | Application Support durable store | Atomic JSON (`write_file_atomic`) |
| Encrypted secret storage | WebCrypto AES-GCM | AndroidKeyStore AES-GCM | iOS Keychain | Host/App storage |
| Deep links & OAuth callback bridge | URL / `dispatchDeepLink` | Intent filter + `MainActivity` | URL schemes + `App.swift` | Window lifecycle + deep link |
| Native host effects (clipboard, share, files, geo, bio, camera, push, BLE) | Web APIs / Bridge | `StudioAndroid` bridge | `StudioNativeBridge` | WebView2 / WKWebView / WebKitGTK |
| Release packaging & CycloneDX 1.5 SBOM (`--release`) | CSP + SRI + `sbom.json` | Gradle R8 + signing + `sbom.json` | SwiftPM + `xtool` + `sbom.json` | Self-contained + MSIX/DMG/desktop + `sbom.json` |

*Web/Android/iOS bundles ship flattened `.mt` source evaluated inside a persistent `spid3r.wasm` session; a build-time secret scanner (`BuildWeb.scan_secrets`) and `spid3r check --deny-warnings` gate run automatically on every build. Never embed server secrets in client bundles.*

---

## Why Spid3r Studio?

- **Full Spid3r v1.5.0 Compatibility:** Supports first-class `enum` + exhaustive `match`, `interface` / `implements`, named imports (`import { a, b as c } from "..."`), `.mt` sources, destructuring `let (a, b) = ...`, 26 embedded stdlib modules (`semver`, `uuid`, `tz`, `toml`, `yaml`, `xml`, etc.) across both native and `spid3r.wasm`, and v1.5.0 desktop window lifecycle APIs (`gui_size`, `gui_min_size`, `gui_theme`, `gui_bg_color`, `gui_icon`, `gui_devtools`, `resize`/`focus`/`theme_changed`/`file_drop`/`before_close`).
- **True 6-OS Reach:** Compile standalone desktop executables (Windows, macOS, Linux), offline-ready WebAssembly Worker PWAs with CSP nonces and SRI, Android Gradle/Kotlin projects, and iOS SwiftPM `.ipa` packages from one `app.mt`.
- **Minimal 3-Tab Desktop Control Panel (`SPID3R App Studio`):** Write code in VS Code in your project folder (apps live anywhere on disk), then use the clean 3-tab Control Panel (`Projects`, `Build`, `Setup`) to switch/create UI Apps or CLI programs, run Desktop/Web/CLI previews, test + lint MVC architecture (`ARCH-01`..`ARCH-06`), set up SDKs, and build for 6 OS targets.
- **Enterprise-Ready App Primitives:** Built-in `studio/Cache` (L1 LRU+TTL & L2 SWR), `studio/Cookies` (RFC-6265 Cookie Jar), `studio/Session` (Vault-backed tokens & atomic wipe), `studio/Validate` (fluent field validator), `studio/EventBus` (pub/sub), and `studio/Log` (redacted ring logger), plus `spid3r run studio.mt new --template mvc|minimal` and `check --arch`.
- **No-Mac iOS Deployment:** Integrated `xtool 1.24.0` + Darwin Swift SDK + chunked `16 KB` USB installer (`ios_install_ipa.py`) builds, signs, and deploys `.ipa` packages from Windows/WSL2 or Linux.
- **Clean 3-Layer Architecture:** A tidy SDK source repo (`frameworks/`, `core/`, `packages/`, `docs/`, `examples/`), a per-user SDK home (`%LOCALAPPDATA%\AppStudio` / `~/.appstudio` — installed toolchains, caches, logs, PATH shims via `studio install`), and self-contained apps created in any folder via `studio new`.

---

## Prerequisites — Install Spid3r v1.5.0

**Spid3r Studio v1.5.0 targets Spid3r v1.5.0.** Install `spid3r` (alias `sp`) and ensure it is on your `PATH` before running any `spid3r run studio.mt ...` command.

### Windows
- **Microsoft Store (recommended):** Install [Spid3r](https://apps.microsoft.com/detail/9NPH5XX0F6KF) (`9NPH5XX0F6KF`) for instant `spid3r`, `sp`, `yamc`, `yamcvm`, `spvm`, `spkg`, and `spid3r-control` commands on `PATH`.
- **Installer:** Download `Spid3r-Setup-<version>.exe` from the [Spid3r Releases](https://github.com/needyamin/spid3r/releases) page.

### Linux / macOS
```sh
curl -fsSL https://raw.githubusercontent.com/needyamin/spid3r/main/install.sh | sh
```
- **VS Code Extension:** Install [Spid3r Formatter (`ANSNEWTECH.spid3r-formatter`)](https://marketplace.visualstudio.com/items?itemName=ANSNEWTECH.spid3r-formatter) for `.mt` syntax highlighting, LSP, and formatting.

### Verify Your Environment
Run from the repository root:
```powershell
spid3r run studio.mt doctor
```

---

## 30-Second Quick Start

### 1. Launch the Visual Control Panel
Double-click **`AppStudio.bat`** on Windows, or run:
```powershell
spid3r run studio.mt gui
```

### 2. Build, Preview & Test from the CLI
```powershell
spid3r run studio.mt install                             # Optional: install the SDK + studio command to the per-user home
spid3r run studio.mt new MyApp                           # Scaffold MVC app in ./MyApp (or --template minimal)
spid3r run studio.mt run examples/demo                  # Native desktop WebView preview
spid3r run studio.mt dev examples/demo                  # Live hot-reload desktop window
spid3r run studio.mt dev examples/demo --target web     # Live-reload Web/PWA LAN server
spid3r run studio.mt check examples/demo --arch         # Static compiler + ARCH-01..06 lint
spid3r run studio.mt build examples/demo --target web --release
spid3r run studio.mt build examples/demo --target desktop --release
spid3r run studio.mt build examples/demo --target android
spid3r run studio.mt ios run examples/demo              # Build, sign & USB-install .ipa
spid3r run studio.mt test                                # fmt --check + --deny-warnings + 6 suites
node --test core/tests/client_js.test.mjs                    # ClientJS + wasmhost + spid3r.wasm suite
```

---

## 3-Layer Project Structure

![Spid3r Studio 3-Layer Architecture & 6-Platform Pipeline](docs/diagrams/architecture-overview.svg)

```text
1. SDK SOURCE (this repo)
AppStudio/
├── studio.mt         # Slim CLI router (gui, new, run, dev, check, build, ios, test, clean, upgrade, install, toolchain, doctor)
├── AppStudio.bat         # Windows double-click Control Panel launcher (dev mode)
├── frameworks/           # Declarative UI framework (studio/), 6-OS SDK templates (targets/), starter templates
├── core/                 # MVC Control Panel (gui/), CLI driver (cli/), FlatKit bundler, Diagnostics, Recovery & tests/
├── packages/             # Checksum-pinned toolchain catalog (catalog.json) driving on-demand installs
├── docs/                 # Developer Handbook (documentation.html), guides, tutorials, references, diagrams, logs
└── examples/             # examples/demo showcase app (user apps are created anywhere)

2. SDK HOME (per-user, created by `studio install`)
%LOCALAPPDATA%\AppStudio\          (Windows)   ~/.appstudio/        (Linux/macOS)
├── bin/studio.bat                 # `studio` launcher shim (add to PATH once)
├── sdk/                           # Installed framework + CLI (resolved via APPSTUDIO_HOME)
├── toolchains/                    # xtool, wasm-runtime, installers — downloaded on demand
└── cache/, logs/

3. USER APP (anywhere on disk, created by `studio new MyApp`)
MyApp/
├── studio.json                    # Manifest (name, bundleID, version, architecture)
├── app.mt + main.mt       # Composition root + native entry
├── config/ models/ repositories/ services/ controllers/ views/ components/ tests/
├── vendor/studio/                 # Pinned copy of the runtime framework
└── build/                         # Per-target outputs (git-ignored)
```

![Spid3r Studio MVC Control Panel Architecture](docs/diagrams/mvc-control-panel.svg)

---

## Documentation & Contributing

| Document | Audience & Purpose |
| :--- | :--- |
| **[Architecture Guide](ARCHITECTURE.md)** | System design, runtime execution models, FlatKit bundler, and security gates |
| **[Getting Started Guide](docs/guides/getting-started.md)** | Step-by-step onboarding for Desktop, Web/PWA, Android, and iOS |
| **[Development Workflow](docs/guides/development-workflow.md)** | Daily dev loop, hot-reload, debugging, testing pyramid, and release checklist |
| **[Spid3r v1.5.0 Tutorial](docs/tutorials/matrix-language-tutorial.md)** | Authoring `.mt` apps with `enum`/`match`, `Store`, stdlib, and window hooks |
| **[Configuration Reference](docs/references/configuration-reference.md)** | Complete `studio.json` schema, CLI flags, and environment variables |
| **[Contributing Guide](CONTRIBUTING.md)** | Coding conventions, extension recipes, verification gates, and PR checklist |
| **[Developer Handbook (HTML)](docs/documentation.html)** | Standalone visual handbook (open in any browser or inside the Control Panel) |
| **[MIT License](LICENSE.md)** | Open-source license and third-party notices |
