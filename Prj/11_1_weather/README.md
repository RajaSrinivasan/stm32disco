# 11_1_weather

BME280 only: logs temperature, pressure and humidity on USART2 every 10 s. Standalone at `0x08000000`. LEDs: green = alive, red steady = BME280 init failed or wrong chip id, orange blink = sample. Same source is linked at `0x08010000` by `11_4_weather_boot`.

Shared code, flash layout, build and flashing: `../11_shared/README.md`.
