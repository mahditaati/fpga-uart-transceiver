# ModelSim: in the Transcript window ->  cd <path>/fpga-uart-transceiver/do   then   do run_OnePulser.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Debouncer.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/OnePulser_tb.v
vsim -voptargs=+acc work.OnePulser_tb
add wave sim:/OnePulser_tb/clk sim:/OnePulser_tb/rst sim:/OnePulser_tb/send sim:/OnePulser_tb/valid
add wave -radix unsigned sim:/OnePulser_tb/uut/ps sim:/OnePulser_tb/pulses sim:/OnePulser_tb/errors
run -all
wave zoom full
