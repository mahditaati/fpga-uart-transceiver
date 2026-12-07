# ModelSim: in the Transcript window ->  cd <path>/UART_Lab3/do   then   do run_Transmitter.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/Transmitter_tb.v
vsim -voptargs=+acc work.Transmitter_tb
add wave -radix hex sim:/Transmitter_tb/clk
add wave -radix hex sim:/Transmitter_tb/rst
add wave -radix hex sim:/Transmitter_tb/valid
add wave -radix binary sim:/Transmitter_tb/data
add wave -radix hex sim:/Transmitter_tb/ser
add wave -radix hex sim:/Transmitter_tb/errors
add wave -radix hex sim:/Transmitter_tb/k
add wave -radix hex sim:/Transmitter_tb/got
add wave -divider internal
add wave -radix unsigned sim:/Transmitter_tb/uut/TX_Controller/ps
add wave -radix hex sim:/Transmitter_tb/uut/ShiftRegister/q
run -all
wave zoom full
