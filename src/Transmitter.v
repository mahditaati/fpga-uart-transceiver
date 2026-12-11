`timescale 1ns/1ns
// Transmitter: TX_Controller + CounterData + ShiftRegister + output mux.
// Runs on the slow clock, one bit per clock.
module Transmitter (
    input  wire       clk,     // clk_Slow
    input  wire       rst,
    input  wire       valid,   // from One-Pulser
    input  wire [7:0] data,    // SW[7:0]
    output wire       ser      // serial line
);
    wire ldC, cntD, coD, load, shift, sel, sout;

    TX_Controller TX_Controller (
        .clk(clk), .rst(rst), .valid(valid), .coD(coD),
        .ldC(ldC), .cntD(cntD), .load(load), .shift(shift), .sel(sel)
    );

    // 10 bits per frame: start + 8 data + stop
    Counter #(.N(10)) CounterData (
        .clk(clk), .rst(rst), .init(ldC), .cnt(cntD), .co(coD)
    );

    TX_ShiftRegister ShiftRegister (
        .clk(clk), .rst(rst), .load(load), .shift(shift),
        .data(data), .sout(sout)
    );

    // output multiplexer
    assign ser = sel ? sout : 1'b1;
endmodule
