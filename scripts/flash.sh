#!/usr/bin/env bash
# Flash torabo-tsuki LP firmware to a BLE Micro Pro (UF2 bootloader).
#
#   torabo-flash left            # left half  (trackball, central)
#   torabo-flash right           # right half (peripheral)
#   torabo-flash reset           # settings_reset — erases Bluetooth pairings
#   torabo-flash path/to/x.uf2   # any .uf2
#
# Run it first, THEN switch the half OFF and plug in USB: it waits for the
# BLEMICROPRO drive, copies the file and waits for the board to reboot.
#
# Env:
#   FIRMWARE_DIR   where left/right/reset look for .uf2 files
#                  (default: the firmware/ folder of the flake this was built from,
#                   else ./firmware in the current git repo)
#   FLASH_TIMEOUT  seconds to wait for the drive (default 120)
set -euo pipefail

readonly VOLUME_NAME="BLEMICROPRO"
readonly TIMEOUT="${FLASH_TIMEOUT:-120}"

usage() {
  cat >&2 <<'EOF'
usage: torabo-flash left|right|reset|<file.uf2>
  left    left half  (trackball, central)
  right   right half (peripheral)
  reset   settings_reset — erases Bluetooth pairings
Run it first, then switch the half OFF and plug in USB.
EOF
}

firmware_dir() {
  if [[ -n "${FIRMWARE_DIR:-}" ]]; then
    printf '%s\n' "$FIRMWARE_DIR"
  elif [[ -n "${FIRMWARE_DIR_DEFAULT:-}" && -d "${FIRMWARE_DIR_DEFAULT}" ]]; then
    printf '%s\n' "$FIRMWARE_DIR_DEFAULT"
  else
    printf '%s/firmware\n' "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
  fi
}

resolve_uf2() {
  local dir
  dir="$(firmware_dir)"
  case "${1:-}" in
    left)  printf '%s\n' "$dir/torabo_tsuki_lp_left_central.uf2" ;;
    right) printf '%s\n' "$dir/torabo_tsuki_lp_right_peripheral.uf2" ;;
    reset) printf '%s\n' "$dir/settings_reset-bmp_boost-zmk.uf2" ;;
    *.uf2) printf '%s\n' "$1" ;;
    *)     return 1 ;;
  esac
}

# Where the OS mounts the bootloader drive (macOS, then common Linux automount paths).
find_volume() {
  local user="${USER:-$(id -un)}" candidate
  for candidate in "/Volumes/$VOLUME_NAME" "/run/media/$user/$VOLUME_NAME" "/media/$user/$VOLUME_NAME"; do
    if [[ -f "$candidate/INFO_UF2.TXT" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

main() {
  local uf2 volume waited=0
  if ! uf2="$(resolve_uf2 "${1:-}")"; then
    usage
    exit 2
  fi
  if [[ ! -f "$uf2" ]]; then
    echo "error: firmware not found: $uf2" >&2
    exit 1
  fi

  echo "firmware: $uf2"
  echo "waiting for $VOLUME_NAME — switch the half OFF, then plug in USB (timeout ${TIMEOUT}s)…"
  until volume="$(find_volume)"; do
    if (( waited >= TIMEOUT )); then
      echo "error: $VOLUME_NAME did not appear. Is the switch OFF and the cable a data cable?" >&2
      exit 1
    fi
    sleep 1
    waited=$(( waited + 1 ))
  done

  echo "found bootloader at $volume — copying…"
  # The board reboots as soon as it has the whole file, so the volume vanishes mid-copy and
  # cp may report an error even on success. macOS: -X skips extended attributes (._ files),
  # which some UF2 bootloaders reject. Use the system cp, not GNU coreutils (no -X there).
  if [[ "$(uname -s)" == "Darwin" ]]; then
    /bin/cp -X "$uf2" "$volume/" 2>/dev/null || true
  else
    cp "$uf2" "$volume/" 2>/dev/null || true
    sync || true
  fi

  waited=0
  while [[ -d "$volume" ]] && (( waited < 30 )); do
    sleep 1
    waited=$(( waited + 1 ))
  done
  if [[ -d "$volume" ]]; then
    echo "warning: $VOLUME_NAME is still mounted — the copy may not have completed." >&2
    exit 1
  fi
  echo "done — unplug USB, switch ON."
}

main "$@"
