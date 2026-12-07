`timescale 1ns/1ns
// ============================================================
// Receiver
//   RX_Controller + CounterHalf + CounterFull + CounterData
//   + ShiftRegister.   Runs on the FAST clock (Clk 50 MHz).
//   CLKS_PER_BIT = f_fast / f_slow  (board: %20 -> 20)
// ============================================================
module Receiver #(
    parameter CLKS_PER_BIT = 20
)(
    input  wire       clk,      // Clk_Fast (50 MHz)
    input  wire       rst,
    input  wire       ser,      // RX serial line
    output wire [7:0] dataout,  // DataOut -> LED[7:0]
    output wire       ready     // one-clock pulse when a byte is valid
);
    localparam HALF_BIT = CLKS_PER_BIT / 2;

    wire cntH, coH, cntF, coF, cntD, coD, shift;

    RX_Controller RX_Controller (
        .clk(clk), .rst(rst), .ser(ser),
        .coH(coH), .coF(coF), .coD(coD),
        .cntH(cntH), .cntF(cntF), .cntD(cntD),
        .shift(shift), .ready(ready)
    );

    Counter #(.N(HALF_BIT)) CounterHalf (
        .clk(clk), .rst(rst), .init(1'b0), .cnt(cntH), .co(coH)
    );

    Counter #(.N(CLKS_PER_BIT)) CounterFull (
        .clk(clk), .rst(rst), .init(1'b0), .cnt(cntF), .co(coF)
    );

    Counter #(.N(8)) CounterData (
        .clk(clk), .rst(rst), .init(1'b0), .cnt(cntD), .co(coD)
    );

    RX_ShiftRegister ShiftRegister (
        .clk(clk), .rst(rst), .shift(shift), .sin(ser), .q(dataout)
    );
endmodule
