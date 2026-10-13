#!/bin/bash
stty -F /dev/ttyUSB1 115200 cs8 -cstopb -parenb raw -echo
bin/leanlight /dev/ttyUSB1
