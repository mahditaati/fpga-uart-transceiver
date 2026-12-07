`timescale 1ns/1ns
// ============================================================
// Transmitter controller (Huffman coding style)
//   IDLE : ser = 1'b1, counter initialised (ldC)   --valid--> LOAD
//   LOAD : load frame into shift register           ---------> SEND
//   SEND : sel=1 (ser = shift-register LSB), shift, count bits
//          after 10 bits (CoD)                       ---------> IDLE
// ============================================================
module TX_Controller (
    input  wire clk,
    input  wire rst,
    input  wire valid,
    input  wire coD,
    output reg  ldC,
    output reg  cntD,
    output reg  load,
    output reg  shift,
    output reg  sel
);
    localparam IDLE = 2'b00,
               LOAD = 2'b01,
               SEND = 2'b10;

    reg [1:0] ps, ns;

    always @(ps or valid or coD) begin
        ns    = IDLE;
        {ldC, cntD, load, shift, sel} = 5'b0;
        case (ps)
            IDLE: begin ldC = 1'b1;  ns = valid ? LOAD : IDLE; end
            LOAD: begin load = 1'b1; ns = SEND; end
            SEND: begin
                sel   = 1'b1;
                shift = 1'b1;
                cntD  = 1'b1;
                ns    = coD ? IDLE : SEND;
            end
            default: ns = IDLE;
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst) ps <= IDLE;
        else     ps <= ns;
    end
endmodule
