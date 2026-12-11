#!/bin/bash
#
# After "alr build": check that the bootloader sits in flash sectors 0-3
# and write bin/bootloader.bin. Needs arm-eabi-objcopy and python3.

set -e
cd "$(dirname "$0")"
TOOLS=../11_shared/tools
python3 $TOOLS/bootstrap_image.py --self-test
python3 $TOOLS/bootstrap_image.py check-elf bin/bootloader boot
arm-eabi-objcopy -O binary bin/bootloader bin/bootloader.bin
arm-eabi-size bin/bootloader
