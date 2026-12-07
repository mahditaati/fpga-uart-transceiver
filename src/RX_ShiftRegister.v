`timescale 1ns/1ns
// ============================================================
// Receiver shift register (8 bits, serial-in / parallel-out)
// Bits arrive LSB first, so each new bit enters at the MSB and
// the register shifts right. After 8 shifts q = received byte.
// ============================================================
module RX_ShiftRegister (
    input  wire       clk,
    input  wire       rst,
    input  wire       shift,
    input  wire       sin,
    output reg  [7:0] q
);
    always @(posedge clk or posedge rst) begin
        if (rst)        q <= 8'b0;
        else if (shift) q <= {sin, q[7:1]};
    end
endmodule
