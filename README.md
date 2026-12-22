# device-xiaomi-piano

[![CI](https://github.com/Project-ChromaOS/device-xiaomi-piano/actions/workflows/ci.yml/badge.svg)](https://github.com/Project-ChromaOS/device-xiaomi-piano/actions/workflows/ci.yml)
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)
![Kernel: 7.4.0-rc6-piano-chromaos](https://img.shields.io/badge/Kernel-7.4.0--rc6--piano--chromaos-green)
![Device: Xiaomi Pad 8 Pro](https://img.shields.io/badge/Device-Xiaomi%20Pad%208%20Pro%20(piano)-orange)
![SoC: SM8750](https://img.shields.io/badge/SoC-Snapdragon%208%20Elite%20(sm8750)-blue)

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
| **Wi-Fi / Bluetooth** | Qualcomm WCN7860 hw2.0 (`17cb:110e`) | `ath12k_wifi7_pci`, `hci_uart` (`qca`) | BDF + QCA BT firmware in `Project-ChromaOS/firmware` (`wlan/qcom-wcn7860`) |
| **Audio** | ADSP + Q6APM + 4x Foursemi FS19xx | `qcom_q6v5_pas`, `snd_soc_sc8280xp`, `snd_soc_fs19xx` | ALSA UCM2 `Xiaomi-Pad-8-Pro` (`ucm2/conf.d/sm8750/`) |
| **Video Codec** | Iris VPU35 | `qcom_iris` | `qcom/sm8750/vpu35_4v.mbn` |
| **USB-C / DP / Charging** | DWC3 + PMIC GLINK + UCSI + Xiaomi MCA | `dwc3_qcom`, `phy_qcom_qmp_combo`, `pmic_glink_altmode`, `ucsi_glink` | Dual `bq27z561` fuel gauges + `sc8541_charger` |
| **Camera & IR** | OV32D40 / S5KJN1 / DW9768 + SPI IR | `qcom_camss`, `ov32d40`, `s5kjn1`, `dw9768`, `ir_spi` | Sensor modules + `/dev/lircN` |

## Upstream Component Repositories

- **Kernel (`7.4.0-rc6-piano-chromaos`)**: [`Project-ChromaOS/linux-chromaos`](https://github.com/Project-ChromaOS/linux-chromaos) (`arch/arm64/dts/qcom/sm8750-xiaomi-piano-desktop.dts`)
  - Fragment merge order under `arch/arm64/configs/`: `defconfig` + `sm8750-desktop.config` + `sm8750-netfilter.config` + `sm8750-peripherals.config` + `sm8750-waydroid.config` + `piano-desktop-diag.config` + `piano-persistent.config` + `piano-release.config` + `chromaos-fydeos.config`.
- **UEFI Firmware**: [`Project-ChromaOS/UEFI-ChromaOS`](https://github.com/Project-ChromaOS/UEFI-ChromaOS) (based on [`xiaomi-pad-8-pro-development/android_device_xiaomi_piano-uefi`](https://github.com/xiaomi-pad-8-pro-development/android_device_xiaomi_piano-uefi): `Mu-Silicium` + `selector` + Visor boot manager on the ESP — no `uefi_a` or `dtbo_a` partition replacement required)

## Building a Flashable Release

Using the unified [`Project-ChromaOS/build`](https://github.com/Project-ChromaOS/build) orchestrator:

```bash
git clone https://github.com/Project-ChromaOS/build.git && cd build
./compile.sh BOARD=xiaomi-piano TASK=sync
./compile.sh BOARD=xiaomi-piano TASK=validate
sudo ./compile.sh BOARD=xiaomi-piano TASK=image VMWARE=/path/to/chromiumos.vmdk
sudo ./compile.sh BOARD=xiaomi-piano TASK=verify
```

Or directly from the `ChromaOS` repository root (inside Linux / WSL2):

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
  --kver 7.4.0-rc6-piano-chromaos
```

## Flashing (`loopback` dual-boot with Visor)

1. Unlock Bootloader and install [`Project-ChromaOS/UEFI-ChromaOS`](https://github.com/Project-ChromaOS/UEFI-ChromaOS):
   - Either flash `piano-uefi-*-installer.zip` in OrangeFox / TWRP (automatically injects `selector` + `Mu-piano.img` into `boot_a`/`boot_b` and creates a 512 MiB Visor `ESP` if needed),
   - Or test non-destructively once via `fastboot boot boot-uefi.img`.
2. Copy the ChromaOS ESP payload (`esp/loader/entries/chroma-piano.conf` and `esp/fydeos/`) onto your mounted `ESP` without overwriting Visor (`EFI/BOOT/BOOTAA64.EFI`):
   ```bash
   ./flash.sh --release ./dist/xiaomi-piano --esp-mount /mnt/esp
   ```
3. Decompress `fydeos/fydeos.img.gz` and place `fydeos.img` at `<userdata>/media/0/fydeos/fydeos.img` (or `<userdata|win_data>/fydeos/fydeos.img`). ChromaOS's universal `initramfs` probes `win_data`, `Data`, `userdata`, `chroma`, and `linux` automatically.
4. Select **Xiaomi Pad 8 Pro (FydeOS 23.1)** inside the **Visor** boot menu (volume keys move, power selects).

## Community

- **QQ Group (交流群)**: `1092274657`
