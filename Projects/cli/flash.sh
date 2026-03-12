#!/bin/bash
if [ $# -lt 1 ]; then

    alr exec -- arm-eabi-objcopy -Obinary bin/cli bin/cli.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/cli.bin verify reset exit 0x08000000'
else
    alr exec -- arm-eabi-objcopy -Obinary bin/cli_$1 bin/toflash.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'program bin/toflash.bin verify reset exit 0x08000000'
fi