#!/bin/bash

if [ $# -lt 1 ]; then
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/sdcard_log verify reset exit'
else
    toflash=bin/"$1"
    openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c "init; reset halt; program $toflash verify reset exit"
fi