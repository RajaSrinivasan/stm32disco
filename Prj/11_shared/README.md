# 11_x - 12_spiproj split into five small projects

`12_spiproj` (BME280 + microSD on SPI2, nanopb datalogs, SD-card bootloader)
is split into five projects so each piece can be brought up and debugged on
its own. The numbering `11_0` .. `11_4` sits next to the older `11_sdcard`
projectlet, which is unrelated and unchanged.

| Project              | What it is | Flash | Main |
|----------------------|------------|-------|------|
| `11_0_sdcard`        | SD card only: appends `sample,uptime_ms` to `/sd/SAMPLES.CSV` every 5 s | standalone, `0x08000000` | `sdcard_log.adb` |
| `11_1_weather`       | BME280 only: text log of T / P / H every 10 s | standalone, `0x08000000` | `weather_sensor.adb` |
| `11_2_bootloader`    | the SD-card bootloader from `12_spiproj/boot` (byte-identical build) | sectors 0-3, `0x08000000` | `bootloader.adb` |
| `11_3_sdcard_boot`   | `11_0` linked behind the bootloader, plus `bin/bootstrap` | sectors 4-11, `0x08010000` | `../11_0_sdcard/src/sdcard_log.adb` |
| `11_4_weather_boot`  | `11_1` linked behind the bootloader, plus `bin/bootstrap` | sectors 4-11, `0x08010000` | `../11_1_weather/src/weather_sensor.adb` |

All are pure Ada on Ada_Drivers_Library (`../../adl`) and `00_toolkit`, with
`../common.gpr` settings. No nanopb / C: the binary `toolkit.datalogs`
record and the host companion stay in `12_spiproj`.

## Shared code (this directory)

`spi_shared.gpr` is an abstract project that every 11_x project `with`s.
It names `src/` (added to each project's `Source_Dirs`) and the linker
switches for the two flash windows.

* `src/` - `SPI_Bus`, `SD_SPI`, `SD_Volume`, `SD_Log`, `BME280`,
  `Weather_Sample`, copied from `12_spiproj/src` unchanged except that
  `SD_Log.Append` takes an optional `File_Path` (default still
  `/sd/WEATHER.CSV`) so `11_0` can write `SAMPLES.CSV`.
* `ld/` - `layout_symbols.ld` (the flash split), `boot_rom.ld`,
  `app_rom.ld`, `sections.ld`, as in `12_spiproj/ld`; the window scripts
  `INCLUDE` the others by name, found through `-L 11_shared/ld`.
* `tools/` - `bootstrap_image.py` (packs / checks the SD-card `bootstrap`
  file) and `elf_hashes.py`.

## Flash layout

| Region      | Sectors | Address      | Size    |
|-------------|---------|--------------|---------|
| Bootloader  | 0 .. 3  | `0x08000000` | 64 KiB  |
| Application | 4 .. 11 | `0x08010000` | 960 KiB |

`11_3` / `11_4` link with `ld/app_rom.ld` and `-XLOADER=USER` (set in their
`alire.toml`). The bootloader loads MSP and `VTOR` from the application's
vector table at `0x08010000`, and the Ravenscar runtime points `VTOR` at its
own table during startup, so the application needs no code change.
`11_0` / `11_1` use the runtime's normal ROM link at `0x08000000` and need no
bootloader.

## Build

```
cd Prj
./build11x.sh          # all five, stops at the first failure
```

or per project: `alr build && alr exec -- bash ./build_images.sh`. Each
project's ELF, `.bin`, `.map` (and for 11_3 / 11_4 the SD-card `bootstrap`
file and CRC list) end up in its `bin/`; CI job `build_11x` also saves
`bin/build.log`.

## Flashing

```
OCD="openocd -f interface/stlink.cfg -f target/stm32f4x.cfg"
$OCD -c "init; reset halt; program 11_0_sdcard/bin/sdcard_log verify reset exit"
$OCD -c "init; reset halt; program 11_2_bootloader/bin/bootloader verify reset exit"
$OCD -c "init; reset halt; program 11_3_sdcard_boot/bin/sdcard_log_boot verify reset exit"
```

A standalone image (11_0 / 11_1) overwrites the bootloader's sectors, so
flash `11_2` again before using `11_3` / `11_4`. To update through the card,
copy `11_3_sdcard_boot/bin/bootstrap` (or 11_4's) to the root of a FAT card
as `bootstrap` and reset; see `12_spiproj/README.md`, "Bootloader".

Wiring is the same as `12_spiproj` (README "Wiring"): SPI2 on PB13 / PB14 /
PB15 (AF5), SD CS on PB12, BME280 CS on PD8, text log on USART2.
