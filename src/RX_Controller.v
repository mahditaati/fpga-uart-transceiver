`timescale 1ns/1ns
// Receiver controller (Huffman coding style)
//   IDLE: wait while ser = 1, ser = 0 -> HALF
//   HALF: count half a bit, then check the start bit (0 -> DATA, 1 -> IDLE)
//   DATA: count a full bit, shift the sample in; after 8 bits -> STOP
//   STOP: count a full bit, ready = 1 if the stop bit is 1, then -> IDLE
module RX_Controller (
    input  wire clk,
    input  wire rst,
    input  wire ser,
    input  wire coH,
    input  wire coF,
    input  wire coD,
    output reg  cntH,
    output reg  cntF,
    output reg  cntD,
    output reg  shift,
    output reg  ready
);
    localparam IDLE = 2'b00,
               HALF = 2'b01,
               DATA = 2'b10,
               STOP = 2'b11;

    reg [1:0] ps, ns;

    always @(ps or ser or coH or coF or coD) begin
        ns = IDLE;
        {cntH, cntF, cntD, shift, ready} = 5'b0;
        case (ps)
            IDLE: ns = ser ? IDLE : HALF;
            HALF: begin
                cntH = 1'b1;
                if (coH) ns = ser ? IDLE : DATA;
                else     ns = HALF;
            end
            DATA: begin
                cntF = 1'b1;
                if (coF) begin
                    shift = 1'b1;
                    cntD  = 1'b1;
                    ns    = coD ? STOP : DATA;
                end
                else ns = DATA;
            end
            STOP: begin
                cntF = 1'b1;
                if (coF) begin
                    ready = ser;      // valid stop bit
                    ns    = IDLE;
                end
                else ns = STOP;
            end
            default: ns = IDLE;
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst) ps <= IDLE;
        else     ps <= ns;
    end
endmodule
