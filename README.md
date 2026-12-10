# device-xiaomi-piano

Reference device enablement repository for **Xiaomi Pad 8 Pro (`piano` / Qualcomm SM8750)** under [**Project ChromaOS**](https://github.com/Project-ChromaOS/ChromaOS).

## Hardware Support Matrix

| Subsystem | Hardware / IC | Kernel Driver / Component | Notes |
|---|---|---|---|
| **SoC** | Qualcomm SM8750 (Snapdragon 8 Elite) | `sm8750` | 8-core ARM64 (`cpuidle.governor=teo`) |
| **Storage** | UFS (`1d84000.ufs`) | `ufs_mem_hc` (built-in) | Built-in via `piano-persistent.config` |
| **Display & Backlight** | Novatek NT36532 dual-DSI (`3200x2136`) + dual `ktz8866` | `panel-novatek-nt36532`, `msm` (`ae01000.display-controller`), `backlight_ktz8866` | Open-source DRM/KMS + early probe in `device.yaml` |
| **GPU** | Adreno 830 (`3d00000.gpu` + `3d6c000.gmu`) | `drm/msm` + Mesa Turnip/Freedreno (`soc/qcom-adreno`) | No downstream `/dev/kgsl-3d0` |
| **Touchscreen** | Novatek NT36532E THP (`spi1.0`) | `nt36532e_thp`, `spi_geni_qcom` + `piano-touchd` | `piano-touch.conf` reads `/dev/nvt-thp-spi1.0` into `uinput` |
| **Keyboard & Pen Dock** | Nanosic WN8030 + SC96231 | `hid_nanosic_wn8030`, `sc96231_charger` | Keyboard, tablet mode switch, magnetic pen dock |
| **Wi-Fi / Bluetooth** | Qualcomm WCN7860 hw2.0 (`17cb:110e`) | `ath12k_wifi7_pci`, `hci_uart` (`qca`) | BDF + QCA BT firmware in `firmware/firmware.tar.zst` |
| **Audio** | ADSP + Q6APM + 4x Foursemi FS19xx | `qcom_q6v5_pas`, `snd_soc_sc8280xp`, `snd_soc_fs19xx` | ALSA UCM2 `Xiaomi-Pad-8-Pro` (`ucm2/conf.d/sm8750/`) |
| **Video Codec** | Iris VPU35 | `qcom_iris` | `qcom/sm8750/vpu35_4v.mbn` |
| **USB-C / DP / Charging** | DWC3 + PMIC GLINK + UCSI + Xiaomi MCA | `dwc3_qcom`, `phy_qcom_qmp_combo`, `pmic_glink_altmode`, `ucsi_glink` | Dual `bq27z561` fuel gauges + `sc8541_charger` |
| **Camera & IR** | OV32D40 / S5KJN1 / DW9768 + SPI IR | `qcom_camss`, `ov32d40`, `s5kjn1`, `dw9768`, `ir_spi` | Sensor modules + `/dev/lircN` |

## Upstream Component Repositories

- **Kernel (`7.4.0-rc2-piano-fydeos`)**: [`Project-ChromaOS/linux-chromaos`](https://github.com/Project-ChromaOS/linux-chromaos) (`arch/arm64/dts/qcom/sm8750-xiaomi-piano-desktop.dts`)
  - Fragment merge order under `arch/arm64/configs/`: `defconfig` + `sm8750-desktop.config` + `sm8750-peripherals.config` + `piano-desktop-diag.config` + `piano-persistent.config` + `piano-release.config` (plus `sm8750-waydroid.config` for ARC++ / containers).
- **UEFI Firmware**: [`Project-ChromaOS/UEFI-ChromaOS`](https://github.com/Project-ChromaOS/UEFI-ChromaOS) (`configs/sm8750_defconfig`)

## Building a Flashable Release

From the `ChromaOS` repository root (inside Linux / WSL2):

```bash
python3 tools/validate-device.py --device ../device-xiaomi-piano --strict-files

sudo python3 tools/chroma-build.py \
  --vmware /path/to/FydeOS-VMWare-v23.1-Preview1-arm64/chromiumos.vmdk \
  --device ../device-xiaomi-piano \
  --mode loopback \
  --size-gb 20 \
  --gzip \
  --out ./dist/xiaomi-piano

sudo python3 tools/verify-image.py \
  --release ./dist/xiaomi-piano \
  --kver 7.4.0-rc2-piano-fydeos
```

## Flashing (`loopback` mode)

1. Unlock Bootloader and ensure an `ESP` (FAT32) partition and host data partition (`win_data` NTFS, or Android `userdata` ext4/f2fs) exist.
2. Verify integrity and flash `UEFI-ChromaOS` + DTBO:
   ```bash
   ./flash.sh --release ./dist/xiaomi-piano --slot a
   ```
3. Copy `./dist/xiaomi-piano/esp/` contents to the root of your `ESP` partition (`EFI/Boot/bootaa64.efi`, `loader/`, `fydeos/`).
4. Decompress `fydeos/fydeos.img.gz` and place `fydeos.img` at `<HostPartition>/fydeos/fydeos.img`.
