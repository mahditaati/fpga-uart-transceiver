`timescale 1ns/1ns
// Frequency divider: clk_out = clk_in / DIV (DIV must be even).
// 50 MHz / 12 = 4.167 MHz in the lab, 50 MHz / 434 = 115207 Hz for the PC link.
module Freq_Divider #(
    parameter DIV = 12
)(
    input  wire clk_in,
    input  wire rst,
    output reg  clk_out
);
    localparam HALF = DIV / 2;
    localparam W    = (HALF > 1) ? $clog2(HALF) : 1;
    localparam LAST = HALF - 1;

    reg [W-1:0] count;

    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            count   <= {W{1'b0}};
            clk_out <= 1'b0;
        end
        else if (count == LAST[W-1:0]) begin
            count   <= {W{1'b0}};
            clk_out <= ~clk_out;
        end
        else
            count <= count + 1'b1;
    end
endmodule
