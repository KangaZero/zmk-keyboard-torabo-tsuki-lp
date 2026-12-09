# Keymap tools

**Live editor:** https://kangazero.github.io/zmk-keyboard-torabo-tsuki-lp/
(auto-deployed from `tools/` by `.github/workflows/pages.yml`)

Single-file HTML tools — also work offline by opening the file directly. EN / 日本語, light / dark / terminal
themes (terminal = tokyonight-kanga from nix-config), responsive down to phone width.
**Push to keyboard** needs desktop Chrome or Edge (Web Serial); editing and export work everywhere.

| File | What it does |
|---|---|
| `zmk-keymap-editor.html` | Vial-style visual editor → exports `keymap.keymap` (mouse, media, mod-tap, home-row mods, tap-dance, custom DTS) |
| `torabo-tsuki-project.json` | Current editor project — import this to continue editing |
| `zmk-studio-dump.html` | Reads the live keymap off the keyboard via ZMK Studio RPC (USB) → JSON the editor can import |

## Edit → build → flash

```bash
cd ~/zmk-keyboard-torabo-tsuki-lp
open -a "Google Chrome" tools/zmk-keymap-editor.html
```

1. **Import** → `tools/torabo-tsuki-project.json` (first time on a machine; afterwards it autosaves in the browser).
2. Edit keys. Click a key → pick an action; selection auto-advances.
3. **Save project .json** → overwrite `tools/torabo-tsuki-project.json` (keeps the repo copy in sync).
4. **Export .keymap** → replace the config:
   ```bash
   mv ~/Downloads/torabo-tsuki.keymap config/keymap.keymap
   mv ~/Downloads/torabo-tsuki-editor-project.json tools/torabo-tsuki-project.json
   git commit -am "feat(keymap): ..." && git push
   ```
5. Wait for the build and flash — see [`../FLASHING.md`](../FLASHING.md).

## Push to keyboard without flashing

**⚡ Push to keyboard** writes the layout live over USB (same channel as ZMK Studio), shows a reviewable
diff first, then saves it on the keyboard. Close ZMK Studio first.

Studio can only use behaviors already compiled into the firmware, so build-only behaviors get stand-ins:

| Project | Pushed as | Lost until you flash a build |
|---|---|---|
| `&hrm MOD KEY` | `&mt MOD KEY` | balanced flavor + typing guard |
| `&hrm MOD SPACE` | `&kp SPACE` | hold-Ctrl on Space |
| tap-dance | its single-tap action | double-tap / tap→hold |
| `&mmv`, `&msc` | skipped | mouse move/scroll keys |

After flashing a real build, ZMK Studio → **Restore Stock Settings** clears the pushed stand-ins.

## Notes

- The editor only covers `behaviors {}` + `keymap {}` (plus whatever you paste in the **Custom** tab).
  Combos, conditional layers, etc. go in Custom → "Root level".
- Tap-dance slots accept single-parameter actions (`&kp X`, `&mo 1`, `&mkp LCLK`, …).
  Leave **Hold** empty unless hold should do something *different* from tap.
- `zmk-studio-dump.html` needs ZMK Studio closed (the USB serial port is exclusive).
