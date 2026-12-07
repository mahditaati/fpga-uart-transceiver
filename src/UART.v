`timescale 1ns/1ns
// ============================================================
// Top level (DE1 board)
//   push_button(KEY0) -> OnePulser -> Transmitter -> Receiver -> LED
//   SW[7:0] = data,  rst = switch SW9 (1 bit)
//   CLOCK_50 -> Freq_Divider(%12) -> clk_Slow (OnePulser + TX)
//   CLOCK_50 -> Receiver (Clk_Fast)
// ============================================================
module UART #(
    parameter DIV = 12               // clk_Fast / clk_Slow (spec: 12x)
)(
    input  wire       CLOCK_50,
    input  wire       KEY0,          // push button (active low on DE1)
    input  wire [7:0] SW,            // data switches
    input  wire       rst,           // reset (switch SW9 on the board)
    output wire [7:0] LEDR
);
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
        .data(SW), .ser(ser)
    );

    Receiver #(.CLKS_PER_BIT(DIV)) Receiver (
        .clk(CLOCK_50), .rst(rst), .ser(ser),
        .dataout(LEDR), .ready(ready)
    );
endmodule
