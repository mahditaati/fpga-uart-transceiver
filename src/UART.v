`timescale 1ns/1ns
// Top level for the DE1 board
//   KEY[1] -> Debouncer -> OnePulser -> Transmitter -> UART_TXD (RS-232 to PC)
//   Receiver input: the transmitter line (RX_SEL = 0, loopback)
//                   or UART_RXD from the PC (RX_SEL = 1)
//   Receiver -> LEDR[7:0]
//   KEY[0] = reset, SW[7:0] = data, RX_SEL = switch SW9
//   CLOCK_50 -> Freq_Divider -> clk_Slow (OnePulser + Transmitter)
//   CLOCK_50 -> Receiver
//   LEDG[0] = byte received (held until the next send)
//   LEDG[1] = send button pressed, LEDG[2] = reset button pressed
//   DE1 push buttons are active low (pressed = 0).
//   DIV = 12 is the ratio used in the lab (loopback only),
//   DIV = 434 gives 115200 baud for the PC link.
module UART #(
    parameter DIV      = 434,        // clk_Fast / clk_Slow = clocks per bit
    parameter DEBOUNCE = 500000      // 10 ms at 50 MHz
)(
    input  wire       CLOCK_50,
    input  wire [1:0] KEY,           // KEY[0] = reset, KEY[1] = send
    input  wire [7:0] SW,            // data switches
    input  wire       RX_SEL,        // 0 = loopback, 1 = from PC
    input  wire       UART_RXD,
    output wire       UART_TXD,
    output wire [7:0] LEDR,          // received data
    output wire [2:0] LEDG           // status
);
    reg  [1:0] rst_sync;
    reg  [1:0] rxd_sync;
    reg  [1:0] sel_sync;
    reg        received;
    wire       rst, send, clk_Slow, valid, ser, rx_in, ready;

    // reset: set at once when KEY[0] is pressed, released on a clock edge
    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0]) rst_sync <= 2'b11;
        else         rst_sync <= {rst_sync[0], 1'b0};
    end
    assign rst = rst_sync[1];

    Debouncer #(.N(DEBOUNCE)) SendButton (
        .clk(CLOCK_50), .rst(rst), .in(~KEY[1]), .out(send)
    );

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

    assign UART_TXD = ser;

    // UART_RXD and the switch are not synchronous to CLOCK_50
    always @(posedge CLOCK_50 or posedge rst) begin
        if (rst) begin
            rxd_sync <= 2'b11;
            sel_sync <= 2'b00;
        end
        else begin
            rxd_sync <= {rxd_sync[0], UART_RXD};
            sel_sync <= {sel_sync[0], RX_SEL};
        end
    end

    assign rx_in = sel_sync[1] ? rxd_sync[1] : ser;

    Receiver #(.CLKS_PER_BIT(DIV)) Receiver (
        .clk(CLOCK_50), .rst(rst), .ser(rx_in),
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
