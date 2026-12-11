# ModelSim: in the Transcript window ->  cd <path>/fpga-uart-transceiver/do   then   do run_UART_PC.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Debouncer.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/UART_PC_tb.v
vsim -voptargs=+acc work.UART_PC_tb
add wave -radix hex sim:/UART_PC_tb/KEY
add wave -radix hex sim:/UART_PC_tb/SW
add wave -radix hex sim:/UART_PC_tb/RX_SEL
add wave -radix hex sim:/UART_PC_tb/UART_TXD
add wave -radix hex sim:/UART_PC_tb/UART_RXD
add wave -radix hex sim:/UART_PC_tb/ready
add wave -radix hex sim:/UART_PC_tb/LEDR
add wave -radix binary sim:/UART_PC_tb/LEDG
add wave -radix hex sim:/UART_PC_tb/pc_last
add wave -radix decimal sim:/UART_PC_tb/pc_count
add wave -radix decimal sim:/UART_PC_tb/received
add wave -radix decimal sim:/UART_PC_tb/errors
run -all
wave zoom full
