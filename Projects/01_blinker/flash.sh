#!/bin/bash
if [ $# -lt 1 ]; then

    alr exec -- arm-eabi-objcopy -Obinary bin/blinker bin/blinker.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'program bin/blinker.bin verify reset exit 0x08000000'
    exit 0
fi

alr exec -- arm-eabi-objcopy -Obinary bin/blinker_$1 bin/toflash.bin
openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'program bin/toflash.bin verify reset exit 0x08000000'
