# Flashing guide (macOS, Terminal)

Custom keymap firmware for **torabo-tsuki LP (S)**, trackball on the **left**.

Built by GitHub Actions run
[48477626116](https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp/actions/runs/48477626116)
from commit `07dba8b`.

| File | Flash to |
|---|---|
| `firmware/torabo_tsuki_lp_right_peripheral.uf2` | **Right** half (no trackball) — flash first |
| `firmware/torabo_tsuki_lp_left_central.uf2` | **Left** half (trackball) |
| `firmware/settings_reset-bmp_boost-zmk.uf2` | Recovery only — erases Bluetooth pairings |

## 0 — Get the files

```bash
# first time
git clone https://github.com/KangaZero/zmk-keyboard-torabo-tsuki-lp ~/zmk-keyboard-torabo-tsuki-lp
cd ~/zmk-keyboard-torabo-tsuki-lp

# later updates
cd ~/zmk-keyboard-torabo-tsuki-lp && git pull
```

Helper used below — waits for the bootloader drive, then copies the file
(`-X` skips macOS extended attributes, which some UF2 bootloaders choke on):

```bash
flash() {
  local vol=/Volumes/BLEMICROPRO
  echo "Waiting for $vol (switch OFF, then plug USB in)..."
  until [ -f "$vol/INFO_UF2.TXT" ]; do sleep 1; done
  echo "Found bootloader. Copying $1 ..."
  cp -X "$1" "$vol/" 2>/dev/null || true   # drive disconnects mid-copy: error is expected
  until [ ! -d "$vol" ]; do sleep 1; done
  echo "Done — unplug USB, switch ON."
}
```

Paste that into the Terminal once per session (or add it to `~/.zshrc`).

## 1 — Right half (no trackball)

1. Right half power switch **OFF**.
2. Run:
   ```bash
   flash firmware/torabo_tsuki_lp_right_peripheral.uf2
   ```
3. Plug the right half in with a USB **data** cable. If macOS asks "Allow accessory to connect?" → **Allow**.
4. Wait for `Done`. A "Disk Not Ejected Properly" notification is normal.
5. Unplug USB, switch **ON**.

## 2 — Left half (trackball)

6. Left half power switch **OFF**.
7. Run:
   ```bash
   flash firmware/torabo_tsuki_lp_left_central.uf2
   ```
8. Plug the left half in via USB, wait for `Done`.
9. Unplug USB, switch **ON**.
10. Plug USB back into the **left** half (left = central = the half that talks to the computer).

## 3 — Clear old ZMK Studio changes (important)

Studio-saved keymaps live in the keyboard's settings storage, which flashing does **not** erase.
Until reset, they override the new firmware.

11. Open https://zmk.studio in **Chrome or Edge** (Safari has no Web Serial):
    ```bash
    open -a "Google Chrome" https://zmk.studio
    ```
12. **Connect → USB** → pick the keyboard.
13. Menu → **Restore Stock Settings** → confirm.

## 4 — Test (TextEdit / Notes)

| # | Do | Expect |
|---|---|---|
| 14 | Type on both halves | Both halves type |
| 15 | Hold **Shift** thumb + `a` quickly | `A` |
| 16 | **Double-tap Shift**, type `hello world` | `HELLO world` (Caps Word ends at space) |
| 17 | Tap **Space** thumb | Space, instantly |
| 18 | Hold **Space** + `c` | Control+C (Control, not ⌘) |
| 19 | Tap **bottom-left** key | Esc |
| 20 | Hold **bottom-left** + `c` | Control+C |
| 21 | Hold **Lower** + mouse keys | Cursor moves / page scrolls |
| 22 | **Double-tap Lower** | Enter |
| 23 | Type `queen` fast | `queen`, no Esc |
| 24 | Roll the trackball | Cursor moves |

## Troubleshooting

| Problem | Fix |
|---|---|
| `flash` waits forever | Switch must be **OFF** before plugging in. Try another cable/port (avoid unpowered hubs). Check `ls /Volumes`. |
| Right half types nothing | Turn both halves OFF, then ON (right first). Still dead → recovery below. |
| Old layout still active | Redo step 3. |
| Mouse keys dead over Bluetooth | System Settings → Bluetooth → keyboard → **Forget This Device**, re-pair (macOS caches the old HID descriptor). |
| Anything else broken | Flash stock firmware from [upstream releases](https://github.com/sekigon-gonnoc/zmk-keyboard-torabo-tsuki-lp/releases) the same way. |

### Recovery: halves won't connect

> ⚠️ Erases all Bluetooth pairings — you will need to re-pair with your computer.

```bash
flash firmware/settings_reset-bmp_boost-zmk.uf2   # right half: switch OFF, plug in
flash firmware/settings_reset-bmp_boost-zmk.uf2   # left half:  switch OFF, plug in
```

Then switch each half ON and plug in USB for a few seconds (the reset runs), unplug,
and redo steps 1–10 with the real firmware. Re-pair via System Settings → Bluetooth.

The bootloader (`BLEMICROPRO`) is never touched by a normal `.uf2` copy, so
switch-OFF + USB always gets you back into flashing mode — even with a broken keymap.

## Rebuilding after keymap changes

```bash
# edit config/keymap.keymap, then:
git commit -am "feat(keymap): ..." && git push           # Actions builds (~4 min)
gh run watch --exit-status                                # wait for the build
gh run download --name firmware -D /tmp/fw && ls /tmp/fw  # grab the .uf2 files
```
