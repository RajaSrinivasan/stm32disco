#!/bin/bash
#
# After "alr build": check that each ELF sits in its flash window, then
# write bin/weather.bin, bin/bootloader.bin and the SD-card file
# bin/bootstrap (README "Bootloader"). Needs arm-eabi-objcopy and python3.

set -e
cd "$(dirname "$0")"
python3 tools/bootstrap_image.py --self-test
python3 tools/elf_hashes.py --self-test
python3 tools/bootstrap_image.py check-elf bin/bootloader boot
python3 tools/bootstrap_image.py check-elf bin/weather app
arm-eabi-objcopy -O binary bin/bootloader bin/bootloader.bin
arm-eabi-objcopy -O binary bin/weather bin/weather.bin
python3 tools/bootstrap_image.py pack bin/weather.bin bin/bootstrap
python3 tools/bootstrap_image.py check bin/bootstrap
python3 tools/bootstrap_image.py describe bin/bootstrap
python3 tools/elf_hashes.py bin/weather | tee bin/weather.crc32.txt
