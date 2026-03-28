#!/bin/bash
if [ $# -lt 1 ]; then

    #alr exec -- arm-eabi-objcopy -Obinary bin/logger bin/logger.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/crc verify reset exit'
else
    #alr exec -- arm-eabi-objcopy -Obinary bin/logger_$1 bin/toflash.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'program bin/crc verify reset exit'
fi