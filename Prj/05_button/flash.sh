#!/bin/bash
if [ $# -lt 1 ]; then
    #alr exec -- arm-eabi-objcopy -Obinary bin/logger bin/logger.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/button verify reset exit'
else
    toflash=bin/button_"$1"
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c "init; reset halt; program $toflash verify reset exit"
fi