# 11_0_sdcard

SD card only: appends a `sample,uptime_ms` row to `/sd/SAMPLES.CSV` every 5 s. Standalone at `0x08000000`. LEDs: green = alive (toolkit health), red steady = SD init/mount failed (USART2 log says which), orange blink = row written. Same source is linked at `0x08010000` by `11_3_sdcard_boot`.

Shared code, flash layout, build and flashing: `../11_shared/README.md`.

## Wiring

SD card only, on SPI2. The BME280 chip-select PD8 is driven high by
`SPI_Bus.Initialize` but nothing is connected to it here.

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| 5 V supply | 5V | P2-3 (also P2-4) | microSD module VCC | its on-board AMS1117 regulator makes 3.3 V |
| GND | GND | P1-49 | SD GND, adapter GND | one common ground |
| SPI2 SCK | PB13 | P1-37 | SD SCK | AF5 |
| SPI2 MISO | PB14 | P1-38 | SD MISO | AF5 |
| SPI2 MOSI | PB15 | P1-39 | SD MOSI | AF5 |
| microSD CS | PB12 | P1-36 | SD CS | push-pull output, idle high |
| Text log TX | PA2 | P1-14 | USB-serial adapter RXD | USART2, 115200 8N1 |
| Text log RX | PA3 | P1-13 | USB-serial adapter TXD | USART2 |

**Power.** The microSD module (the common 6-pin kind with an AMS1117 3.3 V
regulator and a level shifter) is powered from the Discovery **5V** pin.
Powering it from 3V failed CMD0 (tested 2026-12-07).

| Module | Supply from Discovery | Voltage | Note |
|--------|-----------------------|---------|------|
| microSD module | 5V (P2-3 / P2-4) | 5.0 V | own AMS1117 regulator and level shifter; 3V fails CMD0 |
| USB-serial adapter | none, GND only | 3.3 V logic | USB powers it; leave its 3V3 pin unconnected; do not use a 5 V adapter |
| All modules | GND (P1-49) | 0 V | one common ground |

The SPI2 pins are configured `Floating` in the code
(`../11_shared/src/spi_bus.adb`); the chip-select outputs use the STM32's
internal pull-up. External 10 kΩ pull-ups are optional.

![STM32F4 Discovery with the microSD module on the 5 V rail](doc/wiring_sd.svg)
