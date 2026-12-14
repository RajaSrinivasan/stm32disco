#!/bin/bash
openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/watchdog verify reset exit'
