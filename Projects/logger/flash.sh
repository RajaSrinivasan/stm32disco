#!/bin/bash
if [ $# -lt 1 ]; then

    alr exec -- arm-eabi-objcopy -Obinary bin/logger bin/logger.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/logger.bin verify reset exit 0x08000000'
else
    alr exec -- arm-eabi-objcopy -Obinary bin/logger_$1 bin/toflash.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'program bin/toflash.bin verify reset exit 0x08000000'
fi