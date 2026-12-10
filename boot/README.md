# Xiaomi Pad 8 Pro (`piano`) UEFI

ChromaOS on `piano` uses [**Project-ChromaOS/UEFI-ChromaOS**](https://github.com/Project-ChromaOS/UEFI-ChromaOS) (synced from upstream [`xiaomi-pad-8-pro-development/android_device_xiaomi_piano-uefi`](https://github.com/xiaomi-pad-8-pro-development/android_device_xiaomi_piano-uefi): `Mu-Silicium` + `selector` + **Visor** boot manager).

Unlike full `uefi_a` / `dtbo_a` replacements, it injects a tiny key selector after the Android `boot.img` kernel and leaves stock Qualcomm/Xiaomi firmware partitions untouched:

- **Nothing held** -> UEFI (`Mu-piano.img`) -> **Visor** on the ESP -> Android / ChromaOS (FydeOS)
- **Volume Down** -> `fastboot`
- **Volume Up** -> recovery (`OrangeFox` / `TWRP`)

## Setup

1. Download or build the recovery ZIP (`piano-uefi-*-installer.zip`) from [`Project-ChromaOS/UEFI-ChromaOS`](https://github.com/Project-ChromaOS/UEFI-ChromaOS) GitHub Actions (`UEFI Builder (piano)`), and flash it in OrangeFox / TWRP (decrypt `/data` first if creating a 512 MiB ESP).
2. Or test non-destructively once from fastboot without modifying `boot_a` / `boot_b`:
   ```bash
   ./flash.sh --boot-img /path/to/boot-uefi.img
   ```
