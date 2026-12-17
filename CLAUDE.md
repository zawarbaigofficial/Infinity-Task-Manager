# CLAUDE.md

Guidance for coding agents in the Infinity Task Manager repository.

## Commands

```bash
npm install                  # install JS deps
npm run dev                  # frontend only in a browser against mock data (localhost:1420)
npm run tauri dev            # full app: compiles Rust + opens a native window with real sysinfo data
npm run build                # tsc typecheck + vite build -> dist/
npm run tauri build          # release bundles in target/release/bundle/
npm run tauri build -- --bundles deb,rpm,appimage   # Linux bundles only
cargo run -p itm             # terminal UI (real data; no Node needed)
npx playwright test          # frontend e2e tests against mock data
cargo test --workspace       # Rust tests for itm-core and itm
cargo check --workspace      # fast Rust compile check
appstreamcli validate --no-net packaging/linux/io.github.zawarbaigofficial.InfinityTaskManager.appdata.xml
```

There is no linter. `npm run build`'s `tsc` step is the typecheck gate.

## Architecture

- Rust workspace: `core/` (`itm-core`), `src-tauri/`, `tui/` (`itm` binary).
- System data collection lives in `core/`. `src-tauri/src/lib.rs` is thin `#[tauri::command]`
  wrappers. `tui/` calls the same functions directly.
- Put new backend logic in `core/`, then expose it from both frontends.
- On Windows the first CPU reading takes about 500 ms, so the GUI creates the `Monitor` on a
  background thread (`Arc<Mutex<Option<Monitor>>>`). `get_snapshot`, `get_services` and
  `get_startup_apps` are async with `spawn_blocking`.

### Real and mock paths

`isTauri()` (`src/mockData.ts`) checks for `window.__TAURI_INTERNALS__`. Every data call
branches on it:

```ts
const data = isTauri() ? await invoke("some_command") : mockSomething();
```

When you add a backend capability, add the logic to `core/`, a Tauri command in
`src-tauri/src/lib.rs`, and a mock function in `src/mockData.ts`.

`SystemStats` has struct literals in `core/src/lib.rs` and `src/mockData.ts`; keep both and
`src/types.ts` in sync. `ProcessInfo` is mirrored in `core/src/lib.rs` and `src/mockData.ts`.

Processes/Performance/App history flow through one poll loop in `App.tsx` (one `get_snapshot`
invoke every 1.5 s). Startup apps and Services self-fetch once. One search box in `App.tsx`
passes `filter` to Processes, Details and Services. Disk usage scans on first open and
then only when the user presses Scan; `App.tsx` keeps it mounted hidden after first visit.

### Platform behavior

- Ending a task (`kill_process`) is the only real system mutation.
- Linux Services uses `systemctl` and `systemctl --user`, with scope and Failed status.
- Linux filters threads from the process list (`thread_kind()`), restores long process names
  from `/proc/<pid>/cmdline`, and caches the lookup.
- `ProcessInfo::cpu_usage` is percent of the whole CPU; `SystemStats::cpu_cores` holds each
  logical processor (0-100).
- The GUI stops its 1.5 s poll while the window cannot be seen.

### UI conventions

Processes, Details, Services and Startup apps share `useContextMenu`/`ContextMenu`
(`src/ContextMenu.tsx`). Each table uses `.process-table` / `.table-head` / `.table-body` /
`.row` CSS classes from `App.css`. `measureScrollbarWidth` sets `--scrollbar-width` on
`.process-table`.

Process icons (`src/appIcons.tsx`) match Simple Icons SVGs in `src/assets/brand-icons/`.
The app's own process ("Infinity Task Manager", `itm`) shows `public/infinity-task-manager.svg`.

### Logo and packaging

- Artwork: `public/infinity-task-manager.svg`. After editing, run
  `npx tauri icon "public/infinity-task-manager.svg"`.
- Product name: **Infinity Task Manager**. Package/binary: `infinity-task-manager`.
  Terminal binary: `itm`. Crate: `itm-core`.
- App ID and desktop ID: `io.github.zawarbaigofficial.InfinityTaskManager` /
  `infinity-task-manager.desktop`.
- `packaging/linux/infinity-task-manager.desktop` is used by the source PKGBUILD;
  `src-tauri/assets/infinity-task-manager.desktop.hbs` is used by the deb/rpm bundles.
  Keep both in sync (`Categories=System;Monitor;`).
- AppStream metadata lives in
  `packaging/linux/io.github.zawarbaigofficial.InfinityTaskManager.appdata.xml` and goes into
  the AppImage, `.deb`, `.rpm` and pacman package.
- Every Linux package ships both `infinity-task-manager` and `itm`.

## Workflows

- `.github/workflows/build-linux.yaml`: Linux build on push/PR, uploads `.deb`, `.rpm`,
  `.AppImage` and `itm` archive as artifacts.
- `.github/workflows/release.yaml`: Linux build on `v*` tags, creates a draft release with
  versionless names (`Infinity-Task-Manager-amd64.deb`, `-x86_64.rpm`, `-x86_64.AppImage`,
  `itm-x86_64-unknown-linux-gnu.tar.gz`).
- `.github/workflows/publish-linux.yaml`: on release publish, builds the signed apt and
  pacman repositories on GitHub Pages and uploads AUR packages when secrets are set.
- CI rewrites `pkgver`/`sha256sums` in `packaging/aur/*/PKGBUILD`; do not bump them by hand.

## Releasing

1. Bump the version in `package.json`, the root `Cargo.toml`, `src-tauri/tauri.conf.json`,
   and add a `<release>` entry to the AppStream file.
2. Push a `v*` tag. The **Release (Linux)** workflow creates a draft release.
3. Publish the draft. `publish-linux.yaml` then rebuilds the apt/pacman repositories.

`tauri` and `@tauri-apps/api` must be on the same minor version.
