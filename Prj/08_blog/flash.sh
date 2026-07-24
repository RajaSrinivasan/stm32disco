#!/bin/bash


    #alr exec -- arm-eabi-objcopy -Obinary bin/logger bin/logger.bin
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/blog verify reset exit'
