#!/bin/bash
#
# After "alr build": write bin/weather_sensor.bin. Standalone image at 0x08000000;
# program it with OpenOCD (no bootloader needed):
#   openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
#     -c "init; reset halt; program bin/weather_sensor verify reset exit"

set -e
cd "$(dirname "$0")"
arm-eabi-objcopy -O binary bin/weather_sensor bin/weather_sensor.bin
arm-eabi-size bin/weather_sensor
