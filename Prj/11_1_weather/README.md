# 11_1_weather

BME280 only: logs temperature, pressure and humidity on USART2 every 10 s. Standalone at `0x08000000`. LEDs: green = alive, red steady = BME280 init failed or wrong chip id, orange blink = sample. Same source is linked at `0x08010000` by `11_4_weather_boot`.

Shared code, flash layout, build and flashing: `../11_shared/README.md`.

## Wiring

BME280 only, on SPI2. The SD chip-select PB12 is driven high by
`SPI_Bus.Initialize` but nothing is connected to it here.

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| 3.3 V supply | 3V | P2-5 (also P2-6) | BME280 VCC | **3.3 V only, never 5 V** (absolute max 4.25 V) |
| GND | GND | P1-49 | BME280 GND, adapter GND | one common ground |
| SPI2 SCK | PB13 | P1-37 | BME280 SCL/SCK | AF5 |
| SPI2 MISO | PB14 | P1-38 | BME280 SDO | AF5 |
| SPI2 MOSI | PB15 | P1-39 | BME280 SDA/SDI | AF5 |
| BME280 CS | PD8 | P1-40 | BME280 CSB | push-pull output, idle high. **Was PB11 in spiproj**: PB11 is USART3 RX for the binary log |
| Text log TX | PA2 | P1-14 | USB-serial adapter RXD | USART2, 115200 8N1 |
| Text log RX | PA3 | P1-13 | USB-serial adapter TXD | USART2 |

**Power.** The purple BME280 breakout is powered from the Discovery **3V**
pin **only**. Its absolute maximum is 4.25 V, so never connect it to 5 V.
The microSD module, if you add one later, needs its own 5 V supply.

| Module | Supply from Discovery | Voltage | Note |
|--------|-----------------------|---------|------|
| BME280 | 3V (P2-5 / P2-6) | 3.3 V | **3.3 V only, never 5 V** (absolute max 4.25 V) |
| USB-serial adapter | none, GND only | 3.3 V logic | USB powers it; leave its 3V3 pin unconnected; do not use a 5 V adapter |
| All modules | GND (P1-49) | 0 V | one common ground |

The SPI2 pins are configured `Floating` in the code
(`../11_shared/src/spi_bus.adb`); the chip-select outputs use the STM32's
internal pull-up. External 10 kΩ pull-ups are optional.

![STM32F4 Discovery with the BME280 on the 3.3 V rail](doc/wiring_bme.png)
