# ModelSim: in the Transcript window ->  cd <path>/fpga-uart-transceiver/do   then   do run_Receiver.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Debouncer.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/Receiver_tb.v
vsim -voptargs=+acc work.Receiver_tb
add wave -radix hex sim:/Receiver_tb/clk
add wave -radix hex sim:/Receiver_tb/rst
add wave -radix hex sim:/Receiver_tb/ser
add wave -radix binary sim:/Receiver_tb/dataout
add wave -radix hex sim:/Receiver_tb/ready
add wave -radix hex sim:/Receiver_tb/errors
add wave -radix hex sim:/Receiver_tb/received
add wave -radix hex sim:/Receiver_tb/i
add wave -radix hex sim:/Receiver_tb/expected
add wave -radix hex sim:/Receiver_tb/prev
run -all
wave zoom full
