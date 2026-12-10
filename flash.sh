#!/usr/bin/env bash
set -euo pipefail

# Helper to install built ChromaOS ESP payload onto a Visor-managed ESP
# (Project-ChromaOS/UEFI-ChromaOS, based on android_device_xiaomi_piano-uefi)
# and/or temporary-boot a wrapped boot-uefi.img via fastboot.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSET_DIR="$SCRIPT_DIR"
ESP_MOUNT=""
BOOT_IMG=""
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./flash.sh [--release DIR] [--esp-mount PATH] [--boot-img FILE] [--dry-run]

Options:
  --release DIR     Built ChromaOS output directory (containing esp/ and SHA256SUMS.txt)
  --esp-mount PATH  Mounted ESP directory; installs loader/entries/chroma-piano.conf and esp subdir
                    without overwriting Visor's EFI/BOOT/BOOTAA64.EFI
  --boot-img FILE   Temporary fastboot boot test for a wrapped boot-uefi.img (android_device_xiaomi_piano-uefi)
  --dry-run         Print actions without modifying ESP or invoking fastboot
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --release)
      ASSET_DIR="${2:?missing release dir}"
      shift 2
      ;;
    --esp-mount)
      ESP_MOUNT="${2:?missing esp mount path}"
      shift 2
      ;;
    --boot-img)
      BOOT_IMG="${2:?missing boot-uefi.img}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

if [[ -f "$ASSET_DIR/SHA256SUMS.txt" ]]; then
  (cd "$ASSET_DIR" && sha256sum -c SHA256SUMS.txt)
fi

if [[ -n "$ESP_MOUNT" ]]; then
  ESP_SRC="$ASSET_DIR/esp"
  if [[ ! -d "$ESP_SRC/loader/entries" || ! -d "$ESP_SRC/fydeos" ]]; then
    echo "Missing built ESP payload under $ESP_SRC" >&2
    exit 1
  fi
  run_cmd mkdir -p "$ESP_MOUNT/loader/entries" "$ESP_MOUNT/fydeos"
  run_cmd cp -a "$ESP_SRC/loader/entries/." "$ESP_MOUNT/loader/entries/"
  run_cmd cp -a "$ESP_SRC/fydeos/." "$ESP_MOUNT/fydeos/"
  echo "Installed ChromaOS BLS entry + kernel/DTB/initrd onto Visor ESP at $ESP_MOUNT"
fi

if [[ -n "$BOOT_IMG" ]]; then
  if [[ ! -f "$BOOT_IMG" ]]; then
    echo "Boot image not found: $BOOT_IMG" >&2
    exit 1
  fi
  run_cmd fastboot boot "$BOOT_IMG"
fi

if [[ -z "$ESP_MOUNT" && -z "$BOOT_IMG" ]]; then
  echo "Xiaomi Pad 8 Pro uses Project-ChromaOS/UEFI-ChromaOS (Mu-Silicium + Visor in boot.img)."
  echo "1. Flash piano-uefi-*-installer.zip in OrangeFox/TWRP (or run ./flash.sh --boot-img boot-uefi.img)."
  echo "2. Stage ESP payload: ./flash.sh --release ./dist/xiaomi-piano --esp-mount /mnt/esp"
  echo "3. Place decompressed fydeos.img at <userdata or win_data>/fydeos/fydeos.img"
fi
