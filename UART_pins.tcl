# ============================================================
# DE1 (Cyclone II EP2C20F484C7) pin assignments for top module UART
# Usage (project open in Quartus):  Tools > Tcl Scripts... > select this file > Run
# Then recompile.  Check the pin numbers against the DE1 User Manual.
# ============================================================
set_global_assignment -name FAMILY "Cyclone II"
set_global_assignment -name DEVICE EP2C20F484C7
set_global_assignment -name TOP_LEVEL_ENTITY UART
set_global_assignment -name RESERVE_ALL_UNUSED_PINS "AS INPUT TRI-STATED"
set_global_assignment -name SDC_FILE UART.sdc

# 50 MHz clock
set_location_assignment PIN_L1  -to CLOCK_50

# push buttons: KEY[0] = send, KEY[1] = reset (as in the lab reference pin table)
set_location_assignment PIN_R22 -to KEY\[1\]
set_location_assignment PIN_R21 -to KEY\[0\]

# green LEDs: status
set_location_assignment PIN_V22 -to LEDG\[2\]
set_location_assignment PIN_U21 -to LEDG\[1\]
set_location_assignment PIN_U22 -to LEDG\[0\]

# switches: SW[7:0] data
set_location_assignment PIN_L22 -to SW\[0\]
set_location_assignment PIN_L21 -to SW\[1\]
set_location_assignment PIN_M22 -to SW\[2\]
set_location_assignment PIN_V12 -to SW\[3\]
set_location_assignment PIN_W12 -to SW\[4\]
set_location_assignment PIN_U12 -to SW\[5\]
set_location_assignment PIN_U11 -to SW\[6\]
set_location_assignment PIN_M2  -to SW\[7\]

# red LEDs: received data
set_location_assignment PIN_R20 -to LEDR\[0\]
set_location_assignment PIN_R19 -to LEDR\[1\]
set_location_assignment PIN_U19 -to LEDR\[2\]
set_location_assignment PIN_Y19 -to LEDR\[3\]
set_location_assignment PIN_T18 -to LEDR\[4\]
set_location_assignment PIN_V19 -to LEDR\[5\]
set_location_assignment PIN_Y18 -to LEDR\[6\]
set_location_assignment PIN_U18 -to LEDR\[7\]

export_assignments
puts "UART pin assignments done. Now run Processing > Start Compilation."
