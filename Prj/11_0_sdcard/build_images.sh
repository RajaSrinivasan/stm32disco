#!/bin/bash
#
# After "alr build": write bin/sdcard_log.bin. Standalone image at 0x08000000;
# program it with OpenOCD (no bootloader needed):
#   openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
#     -c "init; reset halt; program bin/sdcard_log verify reset exit"

set -e
cd "$(dirname "$0")"
arm-eabi-objcopy -O binary bin/sdcard_log bin/sdcard_log.bin
arm-eabi-size bin/sdcard_log
