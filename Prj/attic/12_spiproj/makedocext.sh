#!/bin/bash
codemd -D.codemd boot/*.ad* ld/layout_symbols.ld tools/bootstrap_image.py flash.sh
codemd -D.codemd messages/*.proto c_src/shim.c
codemd -D.codemd ../../98_Utils/12_spiproj/src/weather.adb
