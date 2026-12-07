# ============================================================
# Timing constraints for UART (TimeQuest)
# ============================================================
# 50 MHz board clock
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]

# slow clock made by Freq_Divider (%12) -> 4.167 MHz
create_generated_clock -name clk_Slow -source [get_ports {CLOCK_50}] \
    -divide_by 12 [get_registers {*Frq_Divider|clk_out}]

derive_clock_uncertainty

# switches, push button and LEDs are asynchronous to the clocks
set_false_path -from [get_ports {KEY[*] SW[*]}]
set_false_path -to   [get_ports {LEDR[*] LEDG[*]}]
