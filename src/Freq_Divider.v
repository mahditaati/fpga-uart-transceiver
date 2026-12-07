`timescale 1ns/1ns
// ============================================================
// Frequency divider: clk_out = clk_in / DIV   (DIV must be even)
// Spec: %12  ->  50 MHz / 12 = 4.167 MHz slow clock
// ============================================================
module Freq_Divider #(
    parameter DIV = 12
)(
    input  wire clk_in,
    input  wire rst,
    output reg  clk_out
);
    localparam HALF = DIV / 2;
    localparam W    = (HALF > 1) ? $clog2(HALF) : 1;

    reg [W-1:0] count;

    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            count   <= {W{1'b0}};
            clk_out <= 1'b0;
        end
        else if (count == HALF-1) begin
            count   <= {W{1'b0}};
            clk_out <= ~clk_out;
        end
        else
            count <= count + 1'b1;
    end
endmodule
