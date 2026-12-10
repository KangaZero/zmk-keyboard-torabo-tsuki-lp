# Flashing guide

Firmware for **torabo-tsuki LP (S)**, trackball on the **left**.

Built by GitHub Actions run
[48526945587](https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp/actions/runs/48526945587)
from commit `c7ae77e`.

## TL;DR

```bash
nix run github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- left    # then: left half OFF → plug in USB
```

That's it. The command waits for the keyboard, copies the firmware and tells you when to unplug.

---

## 1 — Flash

Do this for each half that needs it (after a keymap change, usually only **left**).

1. Run the command for the half:

   | Half | Command |
   |---|---|
   | **Left** (trackball) | `nix run github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- left` |
   | **Right** | `nix run github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- right` |

2. Slide that half's power switch **OFF**.
3. Plug it in with a USB **data** cable. (macOS may ask "Allow accessory to connect?" → **Allow**.)
4. Wait for `done — unplug USB, switch ON.` A "Disk Not Ejected Properly" notification is normal.
5. Unplug, slide the switch **ON**.
6. Plug USB back into the **left** half (the left half talks to the computer).

> **Flashing both halves?** Do the right half first, then the left.

## 2 — Clear old ZMK Studio changes

Changes saved in ZMK Studio override new firmware until you reset them.

1. Open https://zmk.studio in **Chrome or Edge** (Safari can't talk to USB serial).
2. **Connect → USB** → pick the keyboard.
3. Menu → **Restore Stock Settings** → confirm.

## 3 — Quick test (TextEdit / Notes)

| Do | Expect |
|---|---|
| Type on both halves | both type |
| Hold **A** + `c` | Ctrl+C |
| Hold **Shift** thumb + `a` | `A` |
| Double-tap **Shift**, type `hello world` | `HELLO world` |
| Hold **Lower**, then hold the left middle thumb, roll the ball | page scrolls |
| Hold the left outer thumb + top row | ⊞1…⊞0 (Windows) |
| Roll the ball | cursor moves |

---

## Other ways to run it

| Situation | Command |
|---|---|
| Inside a clone of this repo | `nix run . -- left` |
| Make `torabo-flash` available in a shell | `nix shell github:KangaZero/zmk-keyboard-torabo-tsuki-lp` → `torabo-flash left` |
| Pick up a firmware pushed in the last hour | add `--refresh`: `nix run --refresh github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- left` |
| A specific `.uf2` file | `nix run github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- path/to/file.uf2` |
| No Nix | `./scripts/flash.sh left` from a clone, or drag the file from [`firmware/`](firmware/) onto the `BLEMICROPRO` drive |

| Name | File |
|---|---|
| `left` | `firmware/torabo_tsuki_lp_left_central.uf2` |
| `right` | `firmware/torabo_tsuki_lp_right_peripheral.uf2` |
| `reset` | `firmware/settings_reset-bmp_boost-zmk.uf2` — erases Bluetooth pairings |

Settings: `FLASH_TIMEOUT=300` (seconds to wait for the drive, default 120),
`FIRMWARE_DIR=/some/dir` (use `.uf2` files from another folder).

## Troubleshooting

| Problem | Fix |
|---|---|
| Stuck on `waiting for BLEMICROPRO` | The switch must be **OFF** *before* plugging in. Try another cable or port (avoid unpowered hubs). |
| Right half types nothing | Turn both halves OFF, then ON (right first). Still dead → recovery below. |
| Old layout still active | Redo step 2. |
| Mouse keys dead over Bluetooth | System Settings → Bluetooth → keyboard → **Forget This Device**, then pair again. |
| Anything else broken | Flash the stock firmware from [upstream releases](https://github.com/sekigon-gonnoc/zmk-keyboard-torabo-tsuki-lp/releases) the same way (`… -- path/to/file.uf2`). |

### Recovery: halves won't connect

> ⚠️ Erases all Bluetooth pairings — you will need to pair with your computer again.

1. `nix run github:KangaZero/zmk-keyboard-torabo-tsuki-lp -- reset` → right half OFF → plug in.
2. Same command again → left half OFF → plug in.
3. Switch each half ON, plug in USB for a few seconds (the reset runs), unplug.
4. Flash `right`, then `left` (section 1). Pair again in Bluetooth settings.

The `BLEMICROPRO` bootloader is never overwritten by a `.uf2` copy, so switch-OFF + USB
always gets you back into flashing mode — even with a broken keymap.
