`timescale 1ns/1ns
// ============================================================
// Top level (DE1 board)
//   push_button(KEY0) -> OnePulser -> Transmitter -> Receiver -> LED
//   SW[7:0] = data,  SW[9] = reset
//   CLOCK_50 -> Freq_Divider(%20) -> clk_Slow (OnePulser + TX)
//   CLOCK_50 -> Receiver (Clk_Fast)
// ============================================================
module UART #(
    parameter DIV = 20               // clk_Fast / clk_Slow
)(
    input  wire       CLOCK_50,
    input  wire       KEY0,          // push button (active low on DE1)
    input  wire [9:0] SW,
    output wire [7:0] LEDR
);
    wire rst  = SW[9];
    wire send = ~KEY0;
    wire clk_Slow, valid, ser, ready;

    Freq_Divider #(.DIV(DIV)) Frq_Divider (
        .clk_in(CLOCK_50), .rst(rst), .clk_out(clk_Slow)
    );

    OnePulser onepulser (
        .clk(clk_Slow), .rst(rst), .send(send), .valid(valid)
    );

    Transmitter Transceiver (
        .clk(clk_Slow), .rst(rst), .valid(valid),
        .data(SW[7:0]), .ser(ser)
    );

    Receiver #(.CLKS_PER_BIT(DIV)) Receiver (
        .clk(CLOCK_50), .rst(rst), .ser(ser),
        .dataout(LEDR), .ready(ready)
    );
endmodule
