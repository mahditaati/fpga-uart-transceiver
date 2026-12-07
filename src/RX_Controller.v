`timescale 1ns/1ns
// ============================================================
// Receiver controller (Huffman coding style)
//   IDLE : wait while Ser = 1;  Ser = 0 (falling edge) -> HALF
//   HALF : count half a bit (CntH). On CoH sample the start bit:
//          still 0 -> DATA (valid start), 1 -> IDLE (glitch)
//   DATA : count a full bit (CntF). On CoF: shift the sample into
//          the shift register and count it (CntD).
//          After the 8th bit (CoD) -> STOP
//   STOP : count a full bit. On CoF check the stop bit:
//          1 -> ready pulse (byte valid). Then -> IDLE
// ============================================================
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
