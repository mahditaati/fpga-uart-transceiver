# Timing constraints for UART (TimeQuest)

# 50 MHz board clock
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]

# slow clock made by Freq_Divider, divide_by must be the same as DIV in UART.v
create_generated_clock -name clk_Slow -source [get_ports {CLOCK_50}] \
    -divide_by 434 [get_registers {*Frq_Divider|clk_out}]

derive_clock_uncertainty

# buttons, switches, RS-232 and LEDs are not synchronous to the clocks
set_false_path -from [get_ports {KEY[*] SW[*] RX_SEL UART_RXD}]
set_false_path -to   [get_ports {LEDR[*] LEDG[*] UART_TXD}]
