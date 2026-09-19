#!/bin/bash
codemd -D.codemd ../00_toolkit/src/toolkit-i2c*.ad* ../00_toolkit/src/ht16k33*.ad* ../00_toolkit/src/stts22h.ad*
codemd -D.codemd messages/*.proto messages/*.h
codemd -D.codemd ../98_Utils/09_i2c/src/*.ad*