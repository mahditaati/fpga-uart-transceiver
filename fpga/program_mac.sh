#!/bin/sh
# Program the DE1 (Cyclone II EP2C20) from macOS through its on-board USB-Blaster.
# Needs: brew install openfpgaloader
# Make UART.svf on Windows: Quartus Programmer > add output_files/UART.sof, tick Program/Configure
#   > File > Create/Update > Create JAM, SVF, or ISC File > SVF, 12 MHz, 3.3 V.
# Board: USB cable in the BLASTER port, RUN/PROG switch on RUN, power on.
SVF=${1:-UART.svf}
openFPGALoader -c usb-blaster --freq 6M --detect   # should print: cyclone II, idcode 0x20b30dd
openFPGALoader -c usb-blaster --freq 6M "$SVF"
