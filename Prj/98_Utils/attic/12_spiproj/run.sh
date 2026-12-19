#!/bin/bash
# Binary log port of the board: USART3 (PB10 TX, PB11 RX) through a USB-UART adapter
TTY=${1:-/dev/ttyUSB1}
stty -F $TTY 115200 cs8 -cstopb -parenb raw -echo
bin/weather $TTY ${2:-weather.csv}
