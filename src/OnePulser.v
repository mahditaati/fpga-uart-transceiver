`timescale 1ns/1ns
// ============================================================
// One-Pulser (Huffman coding style)
// IDLE --send--> HIGH --(always)--> LOW --!send--> IDLE
// valid = 1 only in HIGH  => exactly one clock pulse per press
// ============================================================
module OnePulser (
    input  wire clk,
    input  wire rst,
    input  wire send,
    output reg  valid
);
    localparam IDLE = 2'b00,
               HIGH = 2'b01,
               LOW  = 2'b10;

    reg [1:0] ps, ns;

    // combinational part: next state + outputs
    always @(ps or send) begin
        ns    = IDLE;
        valid = 1'b0;
        case (ps)
            IDLE: ns = send ? HIGH : IDLE;
            HIGH: begin valid = 1'b1; ns = LOW; end
            LOW : ns = send ? LOW : IDLE;
            default: ns = IDLE;
        endcase
    end

    // sequential part: state register
    always @(posedge clk or posedge rst) begin
        if (rst) ps <= IDLE;
        else     ps <= ns;
    end
endmodule
