# Flashing guide (macOS)

Custom keymap firmware for **torabo-tsuki LP (S)**, trackball on the **left**.

Built from commit `6b04417` by GitHub Actions run
[48228728082](https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp/actions/runs/48228728082).

## Files

| File | Flash to |
|---|---|
| [`firmware/torabo_tsuki_lp_right_peripheral.uf2`](firmware/torabo_tsuki_lp_right_peripheral.uf2) | **Right** half (no trackball) — flash first |
| [`firmware/torabo_tsuki_lp_left_central.uf2`](firmware/torabo_tsuki_lp_left_central.uf2) | **Left** half (trackball) |
| [`firmware/settings_reset-bmp_boost-zmk.uf2`](firmware/settings_reset-bmp_boost-zmk.uf2) | Recovery only — erases Bluetooth pairings |

To download: open a file link above, then click the download (↓ "Download raw file") button.
Or clone the repo: `git clone https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp`

---

## Part A — Right half (no trackball)

1. Slide the right half's power switch to **OFF**.
2. Connect it to the Mac with a USB **data** cable (charge-only cables will not work).
3. A drive named **`BLEMICROPRO`** appears in Finder's sidebar (and on the Desktop).
   - Open it and confirm `INFO_UF2.TXT` is inside.
   - No drive? Unplug, double-check the switch is OFF, plug in again.
   - On first connect, macOS may ask "Allow accessory to connect?" → **Allow**.
4. Drag **`torabo_tsuki_lp_right_peripheral.uf2`** onto `BLEMICROPRO`.
5. Wait a few seconds — the drive disappears by itself.
   A **"Disk Not Ejected Properly"** notification is normal. Ignore it.
6. Unplug USB.
7. Slide the power switch to **ON**.

## Part B — Left half (trackball)

8. Slide the left half's power switch to **OFF**.
9. Connect it to the Mac via USB.
10. Wait for **`BLEMICROPRO`**, confirm `INFO_UF2.TXT`.
11. Drag **`torabo_tsuki_lp_left_central.uf2`** onto the drive.
12. Wait for the drive to disappear.
13. Unplug USB.
14. Slide the power switch to **ON**.
15. Plug USB back into the **left** half (the left/central half is the one that talks to the computer).

### If Finder refuses to copy (error -36 / copy hangs)

Some macOS versions have trouble copying to UF2 drives via Finder. Use Terminal instead
(`-X` skips the extended attributes macOS normally attaches):

```bash
cp -X ~/Downloads/torabo_tsuki_lp_left_central.uf2 /Volumes/BLEMICROPRO/
```

An error printed *after* the copy (because the drive vanished) is fine.

## Part C — Clear old ZMK Studio changes (important)

Studio-saved keymaps live in the keyboard's settings storage, which flashing does **not** erase.
Until you reset them, they override the new firmware.

16. Open **https://zmk.studio** in **Chrome or Edge** (Safari has no Web Serial support).
17. **Connect → USB** → pick the keyboard.
18. Menu → **Restore Stock Settings** → confirm.
19. Your new layout should now show (Colemak-DH, tap-dances "Shift / CapsWord", "Lower / Enter").

## Part D — Test (TextEdit or Notes)

| # | Do | Expect |
|---|---|---|
| 20 | Type on both halves | Both halves type |
| 21 | Hold **Shift** thumb + `a` quickly | `A` |
| 22 | **Double-tap Shift**, type `hello world` | `HELLO world` (Caps Word ends at space) |
| 23 | Tap **Space** thumb | Space appears instantly |
| 24 | Hold **Space** + `c` | Ctrl+C (on macOS this is Control, not ⌘ — copy is `LGUI`+C) |
| 25 | Hold **Lower** + mouse keys | Cursor moves / page scrolls |
| 26 | **Double-tap Lower** | Enter |
| 27 | Type `queen` fast | `queen`, no Esc |
| 28 | Roll the trackball | Cursor moves |

## Troubleshooting

| Problem | Fix |
|---|---|
| No `BLEMICROPRO` drive | Switch must be **OFF** before plugging in. Try another cable/port (avoid unpowered hubs). |
| Right half types nothing | Turn both halves OFF, then ON (right first). Still dead → recovery below. |
| Old layout still active | Redo Part C. |
| Mouse keys dead over Bluetooth | System Settings → Bluetooth → keyboard → **Forget This Device**, then pair again (macOS caches the old HID descriptor). |
| Anything else broken | Flash the vendor's stock firmware from [upstream releases](https://github.com/sekigon-gonnoc/zmk-keyboard-torabo-tsuki-lp/releases) the same way. |

### Recovery: halves won't connect

> ⚠️ Erases all Bluetooth pairings — you will need to re-pair with your computer.

1. Flash `settings_reset-bmp_boost-zmk.uf2` to **both** halves (Part A steps 1–7 for each).
2. Switch each half ON, plug in USB for a few seconds (the reset runs), unplug.
3. Repeat Parts A and B with the real firmware.
4. Re-pair via System Settings → Bluetooth.

The bootloader (`BLEMICROPRO` drive) is never touched by a normal `.uf2` copy, so switch-OFF + USB
always gets you back into flashing mode — even with a completely broken keymap.

## Rebuilding after keymap changes

1. Edit `config/keymap.keymap` (or export from the keymap editor and replace it).
2. Commit + push → GitHub Actions builds automatically (~4 min).
3. Actions tab → latest run → **Artifacts → firmware** → unzip → flash as above.
