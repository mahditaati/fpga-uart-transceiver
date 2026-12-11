# ModelSim: in the Transcript window ->  cd <path>/fpga-uart-transceiver/do   then   do run_Debouncer.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Debouncer.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/Debouncer_tb.v
vsim -voptargs=+acc work.Debouncer_tb
add wave sim:/Debouncer_tb/clk sim:/Debouncer_tb/rst sim:/Debouncer_tb/in sim:/Debouncer_tb/out
add wave -radix unsigned sim:/Debouncer_tb/uut/count sim:/Debouncer_tb/rises sim:/Debouncer_tb/falls sim:/Debouncer_tb/errors
run -all
wave zoom full
