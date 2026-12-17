# Keymap tools

**Live editor:** https://kangazero.github.io/zmk-keyboard-torabo-tsuki-lp/
(auto-deployed from `tools/` by `.github/workflows/pages.yml`)

Single-file HTML tools — also work offline by opening the file directly. EN / 日本語, light / dark / terminal
themes (terminal = tokyonight-kanga from nix-config), responsive down to phone width. The top bar never wraps:
below ~1300 px (日本語: ~1400 px) its buttons show only icons — hover or focus one for its tooltip.
**Extract** and **Push** (keyboard and ⚡ icons) need desktop Chrome or Edge (Web Serial); editing and export work everywhere.

| File | What it does |
|---|---|
| `zmk-keymap-editor.html` | Vial-style visual editor → exports `keymap.keymap` (mouse, media, mod-tap, home-row mods, tap-dance, combos, custom DTS) |
| `torabo-tsuki-project.json` | Current editor project — import this to continue editing |
| `zmk-studio-dump.html` | Reads the live keymap off the keyboard via ZMK Studio RPC (USB) → JSON the editor can import (the editor's **Extract** does this in one click) |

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

## Extract from keyboard

The keyboard icon in the top bar reads the layout that's on the keyboard now (USB, same channel as ZMK Studio;
close Studio first).

- **No project open** → a new project is built from the keyboard (layers, physical layouts, device name).
- **Project open** → only its layers are replaced, after a confirm showing how many keys differ. Tap-dances,
  combos, trackball and custom code stay. A key whose Push stand-in is what the keyboard holds (`&mt` for `&hrm`,
  a tap-dance's single tap, any `&mmv` / `&msc`) keeps the editor's richer binding, so Extract after Push changes nothing.

## Push to keyboard without flashing

**⚡** (Push to keyboard, in the top bar) writes the layout live over USB (same channel as ZMK Studio), shows a reviewable
diff first, then saves it on the keyboard. Close ZMK Studio first.

Studio can only use behaviors already compiled into the firmware, so build-only behaviors get stand-ins:

| Project | Pushed as | Lost until you flash a build |
|---|---|---|
| `&hrm MOD KEY` | `&mt MOD KEY` | balanced flavor + typing guard |
| `&hrm MOD SPACE` | `&kp SPACE` | hold-Ctrl on Space |
| tap-dance | its single-tap action | double-tap / tap→hold |
| `&mmv`, `&msc` | skipped | mouse move/scroll keys |
| combos | not sent (Studio has no combo API) | every combo |

After flashing a real build, ZMK Studio → **Restore Stock Settings** clears the pushed stand-ins.

## Notes

- The editor covers `behaviors {}`, `combos {}` and `keymap {}` (plus whatever you paste in the **Custom** tab).
  Conditional layers, etc. go in Custom → "Root level".
- **Combos** tab: **+ New combo** → click keys on the board (they toggle) → **Action** → pick from the palette.
  **+ New combo** and **Keys** scroll up to the board; nothing else in the editor scrolls the page for you.
  Combos match key *positions* (`#14`), not letters, so they keep working on every layer you allow.
- Combo and tap-dance lists show the newest first, right under their **+** button. **Sort** cycles
  newest → oldest → A–Z; it only changes the view, export keeps creation order.
  Unfinished combos export as `// … skipped` comments, never as broken devicetree. Build-only: after
  export, a build + flash of the **left** (central) half is enough.
- Tap-dance slots accept single-parameter actions (`&kp X`, `&mo 1`, `&mkp LCLK`, …).
  Leave **Hold** empty unless hold should do something *different* from tap.
- `zmk-studio-dump.html` needs ZMK Studio closed (the USB serial port is exclusive).
