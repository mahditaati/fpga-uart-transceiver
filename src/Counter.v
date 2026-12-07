`timescale 1ns/1ns
// ============================================================
// Generic modulo-N counter used for CounterHalf / CounterFull /
// CounterData.
//   init : synchronous clear (ldC on the board)
//   cnt  : count enable      (CntH / CntF / CntD)
//   co   : carry out, 1 when count == N-1   (CoH / CoF / CoD)
// The counter wraps to 0 on (cnt & co), so it is ready for the
// next use without an extra clear.
// ============================================================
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

    reg [W-1:0] count;

    assign co = (count == N-1);

    always @(posedge clk or posedge rst) begin
        if (rst)
            count <= {W{1'b0}};
        else if (init)
            count <= {W{1'b0}};
        else if (cnt)
            count <= co ? {W{1'b0}} : count + 1'b1;
    end
endmodule
