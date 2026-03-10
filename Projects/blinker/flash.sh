#!/bin/bash

alr exec -- arm-eabi-objcopy -Obinary bin/blinker bin/blinker.bin
openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'program bin/blinker.bin verify reset exit 0x08000000'

