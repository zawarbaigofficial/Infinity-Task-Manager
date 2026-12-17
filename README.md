<p align="center">
  <img src="public/infinity-task-manager.svg" width="72" alt="Infinity Task Manager logo" />
</p>

<h1 align="center">Infinity Task Manager</h1>

<p align="center">
  The default standalone system monitor for <strong>Infinity Linux OS</strong>.
  A fast, open-source process and performance monitor built with
  <a href="https://tauri.app">Tauri</a> and Rust. It comes as a desktop app
  <em>and</em> <code>itm</code>, a terminal UI.
</p>

## What it is

Infinity Task Manager shows what your computer is doing right now: which processes are
running, how much CPU, memory and disk each one uses, and a live rolling history of
system-wide CPU, memory, disk and network activity.

- **Desktop app** (`infinity-task-manager`): a native window using the system webview.
  It installs as the default System Monitor on Infinity Linux OS.
- **Terminal UI** (`itm`): the same eight tabs in a terminal, for SSH sessions and servers.

No telemetry and no background service: it only reads your system while it is open.

## Install on Infinity Linux OS

Every Linux package installs **both** apps: the desktop app (shown as
**Infinity Task Manager** in the app menu, `Categories=System;Monitor;`) and the
terminal UI (`itm`).

### From a release

Open the [latest release](https://github.com/zawarbaigofficial/Infinity-Task-Manager/releases/latest)
and pick the file for Infinity Linux OS:

- [`.deb`](https://github.com/zawarbaigofficial/Infinity-Task-Manager/releases/latest/download/Infinity-Task-Manager-amd64.deb):
  `sudo apt install ./Infinity-Task-Manager-amd64.deb`
- [`.rpm`](https://github.com/zawarbaigofficial/Infinity-Task-Manager/releases/latest/download/Infinity-Task-Manager-x86_64.rpm):
  `sudo dnf install ./Infinity-Task-Manager-x86_64.rpm`
- [`.AppImage`](https://github.com/zawarbaigofficial/Infinity-Task-Manager/releases/latest/download/Infinity-Task-Manager-x86_64.AppImage):
  `chmod +x Infinity-Task-Manager-x86_64.AppImage && ./Infinity-Task-Manager-x86_64.AppImage`

The current release links always give the newest version.

### Just `itm` (terminal only)

```bash
curl -fsSL https://github.com/zawarbaigofficial/Infinity-Task-Manager/releases/latest/download/itm-x86_64-unknown-linux-gnu.tar.gz | tar xz
sudo install itm-pkg/itm /usr/local/bin/
```

### From the Infinity Linux OS package repositories

After the package repository is published from a GitHub release:

```bash
# apt (Debian/Ubuntu based Infinity Linux)
sudo curl -fsSL -o /usr/share/keyrings/infinity-task-manager.asc \
  https://zawarbaigofficial.github.io/Infinity-Task-Manager/KEY.asc
sudo tee /etc/apt/sources.list.d/infinity-task-manager.sources > /dev/null <<'SOURCES'
Types: deb
URIs: https://zawarbaigofficial.github.io/Infinity-Task-Manager
Suites: stable
Components: main
Signed-By: /usr/share/keyrings/infinity-task-manager.asc
SOURCES
sudo apt update && sudo apt install infinity-task-manager
```

```bash
# pacman (Arch based Infinity Linux)
curl -fsSL https://zawarbaigofficial.github.io/Infinity-Task-Manager/KEY.asc | sudo pacman-key --add -
sudo pacman-key --lsign-key "Infinity Task Manager packages"
printf '\n[infinity-task-manager]\nServer = https://zawarbaigofficial.github.io/Infinity-Task-Manager/arch/$arch\n' \
  | sudo tee -a /etc/pacman.conf
sudo pacman -Syu infinity-task-manager
```

Always use `pacman -Syu`, never `-Sy` alone.

### Make it the default system monitor

The packages install `/usr/share/applications/infinity-task-manager.desktop` with
`Categories=System;Monitor;`, so Infinity Linux OS shows it in the **System Monitor**
category. To launch it as `x-scheme-handler` / system-monitor default, set the default
for the `System;Monitor` category in your desktop settings, or run:

```bash
xdg-mime default infinity-task-manager.desktop text/x-system-monitor 2>/dev/null || true
```

The app menu entry is **Infinity Task Manager**. The command is
`infinity-task-manager`.

## Features

- **Processes**: grouped by app, searchable and sortable, with heat-mapped CPU and disk
  usage, right-click **End task**, and an efficiency mode.
- **Performance**: live CPU, memory, disk and network tiles and charts, per-processor
  bars, and real hardware info.
- **Details & Users**: flat process list with real status and owner; processes grouped
  by user account.
- **Startup apps & Services** (Linux): autostart entries and real systemd units
  (`systemctl` and `systemctl --user`), with failed units listed first.
- **Disk usage**: folder tree, space per file type and a treemap. Read-only.
- **App history**: CPU time per app since launch.
- **Terminal UI (`itm`)**: the same tabs over the same `itm-core` backend.

`itm --interval 1000` changes the refresh rate in milliseconds (default 1500, minimum
250). Press `?` inside it for all key bindings.

## Build and run

### Prerequisites

- Node.js 18+ and npm
- Rust stable
- Tauri Linux dependencies: `libwebkit2gtk-4.1-dev libappindicator3-dev librsvg2-dev patchelf`

### Commands

```bash
npm install                  # install frontend deps
npm run dev                  # browser preview with mock data (localhost:1420)
npm run tauri dev            # real desktop app
npm run tauri build          # release bundles in target/release/bundle/
cargo run -p itm             # terminal UI
cargo test --workspace       # Rust tests
```

For a Linux-only release build:

```bash
npm run tauri build -- --bundles deb,rpm,appimage
```

### GitHub Actions (Linux build)

- `.github/workflows/build-linux.yaml` builds the Linux app and `itm` on every push and
  pull request. Download the `.deb`, `.rpm`, `.AppImage` and `itm` archive from the run's
  **Artifacts**.
- `.github/workflows/release.yaml` runs on `v*` tags and creates a draft release with
  `Infinity-Task-Manager-amd64.deb`, `Infinity-Task-Manager-x86_64.rpm`,
  `Infinity-Task-Manager-x86_64.AppImage` and `itm-x86_64-unknown-linux-gnu.tar.gz`.
- `.github/workflows/publish-linux.yaml` publishes the update repositories on release.

### Releasing

1. Bump the version in `package.json`, `Cargo.toml` and `src-tauri/tauri.conf.json`.
2. Push a `v*` tag and wait for the **Release (Linux)** workflow.
3. Publish the draft release.

## Project structure

```
src/                  React + TypeScript frontend
core/                 itm-core: all system data collection
src-tauri/            Tauri shell and app config
tui/                  itm: terminal UI (ratatui + crossterm)
tests/                Playwright frontend tests
packaging/            Linux packaging: desktop entry, AppStream, apt, pacman, AUR
.github/workflows/    Linux CI build, release and repository publishing
public/               App logo
```

## License

[MIT](LICENSE)
