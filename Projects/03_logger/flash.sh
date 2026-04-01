#!/bin/bash
set -euo pipefail

program="logger"

if [ $# -lt 1 ]; then
    openocd \
        -f interface/stlink.cfg \
        -f target/stm32f4x.cfg \
        -c "program bin/${program} verify reset exit"
else
    openocd \
        -f interface/stlink.cfg \
        -f target/stm32f4x.cfg \
        -c "program bin/${program}_${1} verify reset exit"
fi