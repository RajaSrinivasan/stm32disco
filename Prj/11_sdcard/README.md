# 11_0_sdcard

SD card only: appends a `sample,uptime_ms` row to `/sd/SAMPLES.CSV` every 5 s. Standalone at `0x08000000`. LEDs: green = alive (toolkit health), red steady = SD init/mount failed (USART2 log says which), orange blink = row written. Same source is linked at `0x08010000` by `11_3_sdcard_boot`.

Shared code, flash layout, build and flashing: `../11_shared/README.md`.
