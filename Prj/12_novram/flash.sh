#!/bin/bash
openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c 'init; reset halt; program bin/novram verify reset exit'
