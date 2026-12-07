`timescale 1ns/1ns
// ============================================================
// Top level (DE1 board)
//   KEY[0] (push button) -> OnePulser -> Transmitter -> Receiver -> LEDR
//   KEY[1] = reset (push button),  SW[7:0] = data
//   CLOCK_50 -> Freq_Divider(%12) -> clk_Slow (OnePulser + TX)
//   CLOCK_50 -> Receiver (Clk_Fast)
//   Green LEDs:  LEDG[0] = byte received (held until the next send)
//                LEDG[1] = send button pressed
//                LEDG[2] = reset button pressed
//   DE1 push buttons are active low (pressed = 0).
// ============================================================
module UART #(
    parameter DIV = 12               // clk_Fast / clk_Slow (spec: 12x)
)(
    input  wire       CLOCK_50,
    input  wire [1:0] KEY,           // KEY[0] = send, KEY[1] = reset
    input  wire [7:0] SW,            // data switches
    output wire [7:0] LEDR,          // received data
    output wire [2:0] LEDG           // status
);
    wire send = ~KEY[0];
    wire rst  = ~KEY[1];
    wire clk_Slow, valid, ser, ready;
    reg  received;

    Freq_Divider #(.DIV(DIV)) Frq_Divider (
        .clk_in(CLOCK_50), .rst(rst), .clk_out(clk_Slow)
    );

    OnePulser onepulser (
        .clk(clk_Slow), .rst(rst), .send(send), .valid(valid)
    );

    Transmitter Transceiver (
        .clk(clk_Slow), .rst(rst), .valid(valid),
        .data(SW), .ser(ser)
    );

    Receiver #(.CLKS_PER_BIT(DIV)) Receiver (
        .clk(CLOCK_50), .rst(rst), .ser(ser),
        .dataout(LEDR), .ready(ready)
    );

    // "byte received" flag: set by the ready pulse, cleared by a new send
    always @(posedge CLOCK_50 or posedge rst) begin
        if (rst)        received <= 1'b0;
        else if (ready) received <= 1'b1;
        else if (valid) received <= 1'b0;
    end

    assign LEDG = {rst, send, received};
endmodule
