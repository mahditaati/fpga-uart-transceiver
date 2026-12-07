# ModelSim: in the Transcript window ->  cd <path>/UART_Lab3/do   then   do run_UART.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/UART_tb.v
vsim -voptargs=+acc work.UART_tb
add wave sim:/UART_tb/CLOCK_50 sim:/UART_tb/uut/clk_Slow sim:/UART_tb/KEY0
add wave sim:/UART_tb/rst
add wave -radix binary sim:/UART_tb/SW
add wave sim:/UART_tb/valid sim:/UART_tb/ser sim:/UART_tb/ready
add wave -radix binary sim:/UART_tb/LEDR
add wave -radix unsigned sim:/UART_tb/received sim:/UART_tb/errors
run -all
wave zoom full
