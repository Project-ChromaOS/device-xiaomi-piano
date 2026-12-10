# Firmware

Binary firmware blobs for Xiaomi Pad 8 Pro (`piano`) live in the shared [**Project-ChromaOS/firmware**](https://github.com/Project-ChromaOS/firmware) repository so wireless and SM8750 SoC payloads are deduplicated across devices.

`device.yaml` declares the required sets (`common/regulatory`, `wlan/qcom-wcn7860`, `soc/qcom-sm8750`, `board/xiaomi-piano`), and [`firmware.manifest`](firmware.manifest) records expected SHA256 checksums for verification.
