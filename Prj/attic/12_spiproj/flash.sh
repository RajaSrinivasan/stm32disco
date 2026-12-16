#!/bin/bash
#
# Program the board through the Discovery's ST-LINK.
#
#   ./flash.sh          bootloader (sectors 0-3) and weather (0x08010000)
#   ./flash.sh all      same
#   ./flash.sh boot     bootloader only
#   ./flash.sh app      weather only (the bootloader must already be there)
#   ./flash.sh FILE     bin/FILE, at the addresses recorded in the ELF
#
# OpenOCD erases only the sectors each ELF covers, so "boot" leaves the
# application alone and "app" leaves the bootloader alone. Later
# application updates can go through the SD card instead (README).

OCD="openocd -f interface/stlink.cfg -f target/stm32f4x.cfg"
cd "$(dirname "$0")" || exit 1

# codemd: begin segment=flashsh caption="flash.sh options"
case "${1:-all}" in
    all)
        $OCD -c "init; reset halt; program bin/bootloader verify; program bin/weather verify reset exit" ;;
    boot)
        $OCD -c "init; reset halt; program bin/bootloader verify reset exit" ;;
    app)
        $OCD -c "init; reset halt; program bin/weather verify reset exit" ;;
    *)
        $OCD -c "init; reset halt; program bin/$1 verify reset exit" ;;
esac
# codemd: end
