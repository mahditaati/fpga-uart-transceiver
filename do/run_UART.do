# ModelSim: in the Transcript window ->  cd <path>/fpga-uart-transceiver/do   then   do run_UART.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Debouncer.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/UART_tb.v
vsim -voptargs=+acc work.UART_tb
add wave -radix hex sim:/UART_tb/CLOCK_50
add wave -radix hex sim:/UART_tb/uut/clk_Slow
add wave -radix binary sim:/UART_tb/KEY
add wave -radix binary sim:/UART_tb/SW
add wave -radix hex sim:/UART_tb/uut/send
add wave -radix hex sim:/UART_tb/valid
add wave -radix hex sim:/UART_tb/ser
add wave -radix hex sim:/UART_tb/UART_TXD
add wave -radix hex sim:/UART_tb/ready
add wave -radix binary sim:/UART_tb/LEDR
add wave -radix binary sim:/UART_tb/LEDG
add wave -radix decimal sim:/UART_tb/received
add wave -radix decimal sim:/UART_tb/errors
run -all
wave zoom full
