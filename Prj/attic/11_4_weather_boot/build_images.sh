#!/bin/bash
#
# After "alr build": check that bin/weather_sensor_boot sits in the application window
# (0x08010000), then write bin/weather_sensor_boot.bin and the SD-card update file
# bin/bootstrap for the 11_2 bootloader (12_spiproj/README.md,
# "The bootstrap file"). Needs arm-eabi-objcopy and python3.

set -e
cd "$(dirname "$0")"
TOOLS=../11_shared/tools
python3 $TOOLS/bootstrap_image.py --self-test
python3 $TOOLS/elf_hashes.py --self-test
python3 $TOOLS/bootstrap_image.py check-elf bin/weather_sensor_boot app
arm-eabi-objcopy -O binary bin/weather_sensor_boot bin/weather_sensor_boot.bin
python3 $TOOLS/bootstrap_image.py pack bin/weather_sensor_boot.bin bin/bootstrap
python3 $TOOLS/bootstrap_image.py check bin/bootstrap
python3 $TOOLS/bootstrap_image.py describe bin/bootstrap
python3 $TOOLS/elf_hashes.py bin/weather_sensor_boot | tee bin/weather_sensor_boot.crc32.txt
arm-eabi-size bin/weather_sensor_boot
