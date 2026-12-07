`timescale 1ns/1ns
// ============================================================
// Transmitter shift register (10 bits)
//   load  : {stop=1, data[7:0], start=0}
//   shift : shift right, MSB filled with 1'b1 (idle level)
//   sout  : q[0]  (LSB first)
// ============================================================
module TX_ShiftRegister (
    input  wire       clk,
    input  wire       rst,
    input  wire       load,
    input  wire       shift,
    input  wire [7:0] data,
    output wire       sout
);
    reg [9:0] q;

    assign sout = q[0];

    always @(posedge clk or posedge rst) begin
        if (rst)        q <= 10'b11_1111_1111;
        else if (load)  q <= {1'b1, data, 1'b0};
        else if (shift) q <= {1'b1, q[9:1]};
    end
endmodule
