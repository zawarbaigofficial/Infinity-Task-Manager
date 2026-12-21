# Infinity Task Manager

Infinity Task Manager is the default standalone system monitor and process manager for **Infinity Linux OS**.

It is a complete rename and fork of [Mission Center](https://gitlab.com/mission-center-devs/mission-center).
It monitors CPU, memory, disk, network, GPU, fans and battery. It also shows apps, processes and systemd services, and lets you control them.

This version is **1.0.0**.

## Features

- Live CPU, memory, swap, disk, network, GPU, fan and battery graphs
- Per-app and per-process resource use
- Process actions: stop, kill, suspend, resume and change priority
- Systemd system and user services with start, stop, restart and logs
- App detection with icons
- Light and dark styles, plus configurable units
- Native GTK 4 and libadwaita app written in Rust

## Install on Infinity Linux OS

Download the files from [Releases](https://github.com/zawarbaigofficial/Infinity-Task-Manager/releases/latest):

| File | Use |
|------|-----|
| `Infinity-Task-Manager-amd64.deb` | Debian, Ubuntu and Debian-based Infinity Linux OS systems |
| `Infinity-Task-Manager-x86_64.rpm` | Fedora, openSUSE and RPM-based Infinity Linux OS systems |
| `Infinity-Task-Manager-x86_64.AppImage` | Portable Linux build |

### .deb

```bash
sudo apt install ./Infinity-Task-Manager-amd64.deb
```

### .rpm

```bash
sudo rpm -i Infinity-Task-Manager-x86_64.rpm
# or
sudo dnf install ./Infinity-Task-Manager-x86_64.rpm
```

### AppImage

```bash
chmod +x Infinity-Task-Manager-x86_64.AppImage
./Infinity-Task-Manager-x86_64.AppImage
```

Start the app from your applications menu as **Infinity Task Manager**, or run:

```bash
infinity-task-manager
```

## Requirements

- Linux x86_64
- GLib 2.88 or newer
- GTK 4.22 or newer
- libadwaita 1.9 or newer
- systemd (for the Services page)

The AppImage bundles its libraries. The `.deb` and `.rpm` packages use the system libraries.

## Build from source

You need Meson 1.0.2 or newer, Rust 1.98 or newer, a C compiler, CMake, patch, and the GTK 4, libadwaita, libdrm, libgbm and libudev development packages. On Ubuntu 26.04 or newer:

```bash
sudo apt install blueprint-compiler build-essential cmake curl desktop-file-utils gettext git \
  libadwaita-1-dev libdrm-dev libgbm-dev libudev-dev meson pkg-config
```

Then build:

```bash
meson setup _build --prefix=/usr -Dbuildtype=release
ninja -C _build
sudo ninja -C _build install
```

To run from the build directory, see the environment variables in `src/meson.build` (`MC_RESOURCE_DIR`, `MC_MAGPIE_HW_DB`, `GSETTINGS_SCHEMA_DIR` and `PATH`).

### Build the packages

Use the GitHub Actions workflows:

- **Build Linux** runs on every push and pull request and uploads the `.deb`, `.rpm` and `.AppImage`.
- **Release (Linux)** builds and publishes a GitHub release when the version in `Cargo.toml` and `meson.build` changes.

## License

Infinity Task Manager is free software under the GNU General Public License v3.0 or later. See [COPYING](COPYING).

The original code is Copyright Mission Center Developers and contributors. The Infinity Task Manager rename and Infinity Linux OS integration are changes for this repository.
