#!/bin/bash
codemd -D.codemd ../00_toolkit/src/toolkit-messages*.ad* ../00_toolkit/src/toolkit-datalogs*.ad* ../00_toolkit/src/serial_io-binary*.ad*
codemd -D.codemd messages/*.proto messages/*.h