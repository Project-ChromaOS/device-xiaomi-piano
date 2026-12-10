# device-xiaomi-piano

Reference device enablement package for **Xiaomi Pad 8 Pro (`piano` / Qualcomm SM8750)** under [Project ChromaOS](https://github.com/Project-ChromaOS/ChromaOS).

## Hardware Status
- **SoC**: Qualcomm SM8750 (Snapdragon 8 Elite)
- **GPU**: Adreno 830 (`drm/msm` + Mesa Turnip/Freedreno via `soc/qcom-adreno`)
- **Display & Touch**: Novatek NT36532 dual-DSI (`3200x2136` @ 144 Hz) + `nt36532e_thp` + `piano-touchd`
- **Wi-Fi / BT**: Qualcomm WCN7860 (`ath12k_wifi7_pci`, `hci_uart`)
- **Audio**: ADSP + Q6APM + Foursemi FS19xx + ALSA UCM2 (`Xiaomi-Pad-8-Pro`)
- **Accessories**: Nanosic WN8030 keyboard & pen dock (`hid_nanosic_wn8030`)

## Build

From the `ChromaOS` repository root (inside Linux / WSL2):

```bash
sudo python3 tools/chroma-build.py \
  --vmware /path/to/FydeOS-VMWare-v23.1-Preview1-arm64/chromiumos.vmdk \
  --device ../device-xiaomi-piano \
  --mode loopback \
  --size-gb 20 \
  --gzip \
  --out ./dist/xiaomi-piano
```

## Flashing (`loopback` mode)

1. Unlock Bootloader and ensure an `ESP` (FAT32) and host data partition (`win_data` NTFS, or Android `userdata` ext4/f2fs) exist.
2. Flash UEFI (`UEFI-ChromaOS`) and DTBO:
   ```bash
   fastboot flash dtbo_a firmware/dtbo_a.img
   fastboot flash uefi_a firmware/uefi.img
   ```
3. Copy `esp/` contents to the root of your `ESP` partition (`EFI/Boot/bootaa64.efi`, `loader/`, `fydeos/`).
4. Decompress `fydeos/fydeos.img.gz` and place `fydeos.img` into `<HostPartition>/fydeos/fydeos.img`.
