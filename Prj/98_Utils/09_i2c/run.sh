#!/bin/bash
stty -F /dev/ttyUSB0 115200 cs8 -cstopb -parenb raw -echo
bin/capture /dev/ttyUSB0