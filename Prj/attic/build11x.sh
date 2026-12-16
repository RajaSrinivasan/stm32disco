#!/bin/bash
#
# Not run by CI. The 11_x projects live next to this script under Prj/attic.
# Build the 11_x split of 12_spiproj:
#   11_0_sdcard        SD card logger, standalone at 0x08000000
#   11_1_weather       BME280 weather sensor, standalone at 0x08000000
#   11_2_bootloader    SD-card bootloader, flash sectors 0-3
#   11_3_sdcard_boot   11_0 at 0x08010000 + SD-card "bootstrap" file
#   11_4_weather_boot  11_1 at 0x08010000 + SD-card "bootstrap" file
# Each project's output and its build log go to <project>/bin/.
# Stops at the first project that fails.

export PATH=$PATH:$HOME/bin
cd "$(dirname "$0")" || exit 1
alr -n toolchain --select gnat_arm_elf
pushd ../.. ; source setup.sh ; popd
( cd ../00_toolkit && alr -n build ) || exit 1

for p in 11_0_sdcard 11_1_weather 11_2_bootloader 11_3_sdcard_boot 11_4_weather_boot
do
   echo "=== $p"
   mkdir -p $p/bin
   ( set -o pipefail
     cd $p && ( alr -n build && alr -n exec -- bash ./build_images.sh ) 2>&1 | tee bin/build.log
   ) || { echo "=== $p FAILED"; exit 1; }
done
echo "=== all 11_x projects built"
