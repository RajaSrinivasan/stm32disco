#!/bin/bash
#
# After "alr build": write bin/audio.bin. Standalone image at 0x08000000;
# program it with OpenOCD (or ./flash.sh):
#   openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
#     -c "init; reset halt; program bin/audio verify reset exit"

set -e
cd "$(dirname "$0")"
arm-eabi-objcopy -O binary bin/audio bin/audio.bin
arm-eabi-size bin/audio | tee bin/audio.size.txt
