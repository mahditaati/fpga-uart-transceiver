`timescale 1ns/1ns
// Modulo-N counter (CounterHalf / CounterFull / CounterData).
// init clears it, cnt counts, co = 1 when count == N-1.
// It wraps to 0 on cnt & co, so it is ready for the next use.
module Counter #(
    parameter N = 10
)(
    input  wire clk,
    input  wire rst,
    input  wire init,
    input  wire cnt,
    output wire co
);
    localparam W = (N > 1) ? $clog2(N) : 1;
    localparam LAST = N - 1;

    reg [W-1:0] count;

    assign co = (count == LAST[W-1:0]);

    always @(posedge clk or posedge rst) begin
        if (rst)
            count <= {W{1'b0}};
        else if (init)
            count <= {W{1'b0}};
        else if (cnt)
            count <= co ? {W{1'b0}} : count + 1'b1;
    end
endmodule
