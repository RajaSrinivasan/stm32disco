# 11_3_sdcard_boot

`11_0_sdcard` (source `../11_0_sdcard/src`) linked at `0x08010000` for the `11_2` bootloader. `build_images.sh` checks the window and writes `bin/sdcard_log_boot.bin` and the SD-card update file `bin/bootstrap`.

Shared code, flash layout, build and flashing: `../11_shared/README.md`.
