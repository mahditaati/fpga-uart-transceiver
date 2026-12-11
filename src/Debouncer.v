`timescale 1ns/1ns
// Push button debouncer: two flip-flops for synchronizing, then the
// output only changes after the input has been stable for N clocks
// (500000 clocks = 10 ms at 50 MHz).
module Debouncer #(
    parameter N = 500000
)(
    input  wire clk,
    input  wire rst,
    input  wire in,
    output reg  out
);
    localparam W = (N > 1) ? $clog2(N) : 1;
    localparam LAST = N - 1;

    reg            sync1, sync2;
    reg  [W-1:0]   count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sync1 <= 1'b0;
            sync2 <= 1'b0;
            out   <= 1'b0;
            count <= {W{1'b0}};
        end
        else begin
            sync1 <= in;
            sync2 <= sync1;
            if (sync2 == out)
                count <= {W{1'b0}};
            else if (count == LAST[W-1:0]) begin
                out   <= sync2;
                count <= {W{1'b0}};
            end
            else
                count <= count + 1'b1;
        end
    end
endmodule
