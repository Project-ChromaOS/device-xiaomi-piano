#!/usr/bin/env bash
set -euo pipefail

# Flash UEFI-ChromaOS and DTBO to Xiaomi Pad 8 Pro (piano) via fastboot.
# Supports both raw device repo layout (boot/) and built release layout (firmware/).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SLOT="a"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./flash.sh [--slot a|b] [--release DIR] [--dry-run]

Flashes dtbo_<slot> and uefi_<slot> using fastboot.
Default searches firmware/ or boot/ inside this directory.
EOF
}

ASSET_DIR="$SCRIPT_DIR"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --slot)
      SLOT="${2:?missing slot}"
      shift 2
      ;;
    --release)
      ASSET_DIR="${2:?missing release dir}"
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

if [[ "$SLOT" != "a" && "$SLOT" != "b" ]]; then
  echo "Invalid --slot '$SLOT' (expected 'a' or 'b')" >&2
  exit 2
fi

if [[ -f "$ASSET_DIR/SHA256SUMS.txt" ]]; then
  (cd "$ASSET_DIR" && sha256sum -c SHA256SUMS.txt)
fi

DTBO=""
UEFI=""
for cand in "$ASSET_DIR/firmware/dtbo_a.img" "$ASSET_DIR/boot/dtbo_a.img"; do
  [[ -f "$cand" ]] && DTBO="$cand" && break
done
for cand in "$ASSET_DIR/firmware/uefi.img" "$ASSET_DIR/boot/uefi.img"; do
  [[ -f "$cand" ]] && UEFI="$cand" && break
done

if [[ -z "$DTBO" || -z "$UEFI" ]]; then
  echo "Missing dtbo_a.img or uefi.img under $ASSET_DIR" >&2
  exit 1
fi

run_fb() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] fastboot $*"
  else
    fastboot "$@"
  fi
}

run_fb flash "dtbo_${SLOT}" "$DTBO"
run_fb flash "uefi_${SLOT}" "$UEFI"
echo "Flashed dtbo_${SLOT} and uefi_${SLOT}. Now copy esp/ to your ESP partition and fydeos.img to your host partition."
