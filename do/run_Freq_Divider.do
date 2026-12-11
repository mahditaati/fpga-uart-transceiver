# ModelSim: in the Transcript window ->  cd <path>/fpga-uart-transceiver/do   then   do run_Freq_Divider.do
quit -sim
if {![file exists work]} { vlib work }
vmap work work
vlog -work work ../src/Counter.v ../src/Debouncer.v ../src/Freq_Divider.v ../src/OnePulser.v ../src/TX_Controller.v ../src/TX_ShiftRegister.v ../src/Transmitter.v ../src/RX_Controller.v ../src/RX_ShiftRegister.v ../src/Receiver.v ../src/UART.v
vlog -work work ../tb/Freq_Divider_tb.v
vsim -voptargs=+acc work.Freq_Divider_tb
add wave sim:/Freq_Divider_tb/clk_in sim:/Freq_Divider_tb/rst sim:/Freq_Divider_tb/clk_out
add wave -radix unsigned sim:/Freq_Divider_tb/uut/count sim:/Freq_Divider_tb/errors
run -all
wave zoom full
