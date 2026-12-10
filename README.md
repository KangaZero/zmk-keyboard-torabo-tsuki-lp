<div align="center">

<img src="tools/favicon.svg" width="96" alt="torabo-tsuki logo">

```
 _             _                     _             _    _
| |_ ___  _ __| |__   __ _  ___     | |_ ___ _   _| | _(_)
| __/ _ \| '__| '_ \ / _` |/ _ \____| __/ __| | | | |/ / |
| || (_) | |  | |_) | (_| | (_) |___| |_\__ \ |_| |   <| |
 \__\___/|_|  |_.__/ \__,_|\___/     \__|___/\__,_|_|\_\_|
                                             LP · S · ZMK
```

# torabo-tsuki LP — personal ZMK config

[![Build ZMK firmware](https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp/actions/workflows/build.yml/badge.svg)](https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp/actions/workflows/build.yml)
[![Keymap editor](https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp/actions/workflows/pages.yml/badge.svg)](https://kangazero.github.io/zmk-keyboard-torabo-tsuki-lp/)
![ZMK](https://img.shields.io/badge/ZMK-v0.3-6e40c9)
![Layout](https://img.shields.io/badge/layout-Colemak--DH-bd93f9)
![Board](https://img.shields.io/badge/board-bmp__boost-82aaff)

[Keymap editor](https://kangazero.github.io/zmk-keyboard-torabo-tsuki-lp/) •
[Flashing](FLASHING.md) •
[Tools](tools/README.md) •
[Firmware](firmware/) •
[Upstream](https://github.com/sekigon-gonnoc/zmk-keyboard-torabo-tsuki-lp)

</div>

---

> Fork of [sekigon-gonnoc/zmk-keyboard-torabo-tsuki-lp](https://github.com/sekigon-gonnoc/zmk-keyboard-torabo-tsuki-lp)
> — a low-profile split keyboard with a trackball — with my keymap, prebuilt firmware and a
> browser-based keymap editor.

## Table of Contents

- [Introduction](#introduction)
- [Screenshots](#screenshots)
- [Features](#features)
- [Layers](#layers)
- [Quick start](#quick-start)
- [Editing the keymap](#editing-the-keymap)
- [Repository layout](#repository-layout)
- [Upstream notes (日本語)](#upstream-notes-日本語)
- [Credits](#credits)

## Introduction

> Hold the line between "it types" and "it types *exactly how I think*".

A **Colemak-DH** layout for the torabo-tsuki LP (S size, trackball on the **left**),
tuned for typing in English and Japanese on Windows and macOS. Everything is
driven from one source of truth — `config/keymap.keymap` — which can be edited by
hand or with the [web editor](https://kangazero.github.io/zmk-keyboard-torabo-tsuki-lp/).

## Screenshots

[**→ Open the live editor**](https://kangazero.github.io/zmk-keyboard-torabo-tsuki-lp/)

![Keymap editor — dark theme](tools/screenshots/dark.png)

<table>
  <tr>
    <td width="68%"><img src="tools/screenshots/terminal-ja.png" alt="Terminal theme (tokyonight-kanga), 日本語 UI"></td>
    <td width="32%"><img src="tools/screenshots/mobile.png" alt="Mobile layout, terminal theme"></td>
  </tr>
  <tr>
    <td align="center"><sub>terminal theme · 日本語</sub></td>
    <td align="center"><sub>mobile</sub></td>
  </tr>
</table>

## Features

- **Colemak-DH** base layer with Japanese IME keys (`LANG1` かな / `LANG2` 英数 / `INT4` 変換)
- **App launcher layer** — focus/launch pinned apps on Windows (⊞N) and macOS (⌃⌥⌘N via Shortcuts)
- **Hold-taps without misfires** — a shared `&hrm` behavior (balanced flavor +
  `require-prior-idle-ms`) for `Esc/Q`, `Bksp/;`, `Enter//`, `Ctrl/Space`, `Ctrl/Esc`
- **Tap-dances** — `Shift` / double-tap **Caps Word**, `Lower` / double-tap **Enter**
- **Mouse & media layer** — cursor + scroll keys, clicks, volume, Bluetooth profiles
- **Trackball** — adjustable cursor speed and scroll-on-layer (configured in the editor)
- **Web keymap editor** — EN / 日本語, light / dark / terminal themes, JetBrains Mono + M PLUS 1 Code,
  searchable picker (`音量`, `mouse`, `変換`…), OS / app-launch keys, statusline, works on mobile,
  and can push a layout live over USB without flashing
- **CI** — every keymap push builds firmware on GitHub Actions; editor changes deploy to Pages

## Layers

| # | Name | Reached by | Contents |
|---|---|---|---|
| 0 | Base | — | Colemak-DH, thumb cluster, IME keys |
| 1 | move | hold **Lower** | mouse move / scroll / clicks, media, arrows, Bluetooth |
| 2 | symbols | hold **Raise** | shifted numbers, brackets, quotes |
| 3 | numbers | hold the left middle thumb | numbers, F1–F12 |
| 4 | scroll | hold left middle thumb **on move** | trackball scrolls instead of moving the cursor |
| 5 | launch | hold the left outer thumb | ⊞1–⊞0 (Windows) · ⌃⌥⌘1–0 (macOS Shortcuts) · OS utilities |

## Quick start

Flash the latest firmware — no clone needed (Nix with flakes):

```bash
nix run github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- left
```

1. Run the command.
2. Slide the **left** half's switch **OFF**, plug in USB.
3. Wait for `done`, unplug, switch **ON**.
4. ZMK Studio → **Restore Stock Settings** (once, after flashing).

Use `-- right` for the right half (only needed after ZMK or board updates).
No Nix? Drag the file from [`firmware/`](firmware/) onto the `BLEMICROPRO` drive.
Full guide and troubleshooting: **[FLASHING.md](FLASHING.md)**.

## Editing the keymap

| Change | How | Needs a flash? |
|---|---|---|
| Plain keys, media, layers, `&mt`, Bluetooth | Editor → **⚡ Push to keyboard** (or ZMK Studio) | No |
| `&hrm`, tap-dances, mouse move/scroll keys, trackball | Editor → **Export .keymap** → commit → push | Yes — left half only |

1. Editor → **Import** `tools/torabo-tsuki-project.json` (so you start from the latest layout).
2. Edit, then **Save project .json** and **Export .keymap**.
3. Commit both and push — GitHub Actions builds the firmware (~4 min):
   ```bash
   mv ~/Downloads/torabo-tsuki.keymap config/keymap.keymap
   mv ~/Downloads/torabo-tsuki-editor-project.json tools/torabo-tsuki-project.json
   git commit -am "feat(keymap): ..." && git push
   gh run watch --exit-status
   ```
4. Download the build into `firmware/`, commit, then flash:
   ```bash
   gh run download --name firmware -D /tmp/fw && cp /tmp/fw/*.uf2 firmware/
   git commit -am "chore(firmware): rebuild" && git push
   nix run --refresh github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- left
   ```

Keeping up with upstream:

```bash
git fetch upstream && git rebase upstream/master && git push --force-with-lease
```

## Repository layout

```
config/keymap.keymap      ← the keymap (single source of truth)
config/west.yml           ← pinned ZMK v0.3 + vendor modules
boards/shields/…          ← vendor board definition (unchanged)
build.yaml                ← firmware targets built by CI
firmware/                 ← latest built .uf2 files
flake.nix, scripts/       ← `nix run … -- left|right|reset` flashing helper
tools/                    ← web editor, Studio dump tool, editor project (.json)
.github/workflows/        ← build.yml (firmware), pages.yml (editor deploy)
```

## Upstream notes (日本語)

[torabo-tsuki LP](https://github.com/sekigon-gonnoc/torabo-tsuki-lp)用のZMKファームウェア

* _centralがついているuf2をトラックボールがついている方に、_peripheralを反対側に書き込んでください
* キーマップはkeymap-editorおよびzmk-studioで編集できます

## Credits

- Keyboard, PCB and firmware base: [sekigon-gonnoc](https://github.com/sekigon-gonnoc)
- Firmware: [ZMK](https://zmk.dev)
- Terminal theme: tokyonight-kanga (Tokyo Night Moon + Dracula purple)
