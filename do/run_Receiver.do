# ModelSim: in the Transcript window ->  cd <path>/UART_Lab3/do   then   do run_Receiver.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/Receiver_tb.v
vsim -voptargs=+acc work.Receiver_tb
add wave sim:/Receiver_tb/clk sim:/Receiver_tb/rst sim:/Receiver_tb/ser
add wave -radix binary sim:/Receiver_tb/expected sim:/Receiver_tb/dataout
add wave sim:/Receiver_tb/ready
add wave -radix unsigned sim:/Receiver_tb/received sim:/Receiver_tb/errors
add wave -divider internal
add wave -radix unsigned sim:/Receiver_tb/uut/RX_Controller/ps
add wave sim:/Receiver_tb/uut/RX_Controller/coH sim:/Receiver_tb/uut/RX_Controller/coF sim:/Receiver_tb/uut/RX_Controller/coD sim:/Receiver_tb/uut/RX_Controller/shift
run -all
wave zoom full
