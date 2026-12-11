`timescale 1ns/1ns
// Full system testbench in loopback mode (RX_SEL = 0)
//   CLOCK_50 = 20 ns, DIV = 12 (lab ratio) -> one bit = 240 ns.
//   For each value: set SW[7:0], press KEY[1] (active low) with bounces
//   longer than one slow clock, so without the debouncer it sends twice.
//   Wait for the receiver ready pulse and compare LEDR with SW.
//   UART_TXD must carry the same frame.
module UART_tb;
    parameter DIV      = 12;
    parameter DEBOUNCE = 25;          // 500 ns, longer than one bounce
    reg        CLOCK_50;
    reg  [1:0] KEY;              // KEY[0] = reset, KEY[1] = send (active low)
    reg  [7:0] SW;
    reg        RX_SEL;
    reg        UART_RXD;
    wire       UART_TXD;
    wire [7:0] LEDR;
    wire [2:0] LEDG;
    integer    errors, received, i;

    UART #(.DIV(DIV), .DEBOUNCE(DEBOUNCE)) uut (
        .CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .RX_SEL(RX_SEL),
        .UART_RXD(UART_RXD), .UART_TXD(UART_TXD), .LEDR(LEDR), .LEDG(LEDG)
    );

    initial CLOCK_50 = 1'b0;
    always #10 CLOCK_50 = ~CLOCK_50;

    wire ready = uut.ready;       // receiver ready pulse
    wire ser   = uut.ser;         // serial line
    wire valid = uut.valid;       // one-pulser output

    always @(posedge CLOCK_50)
        if (ready) begin
            received = received + 1;
            if (LEDR !== SW) begin
                errors = errors + 1;
                $display("ERROR  t=%0t SW=%b LEDR=%b", $time, SW, LEDR);
            end
            else
                $display("OK     t=%0t SW=%b LEDR=%b", $time, SW, LEDR);
        end

    always @(ser or UART_TXD)
        if (UART_TXD !== ser) begin
            #1;
            if (UART_TXD !== ser) begin
                errors = errors + 1;
                $display("ERROR  t=%0t UART_TXD is not the transmitter line", $time);
            end
        end

    task press_send;
        input [7:0] d;
        begin
            SW = d;
            #1005;
            for (i = 0; i < 3; i = i + 1) begin   // bounces on press
                KEY[1] = 1'b0; #300;
                KEY[1] = 1'b1; #300;
            end
            KEY[1] = 1'b0;
            #1600;
            if (LEDG[1] !== 1'b1) begin
                errors = errors + 1;
                $display("ERROR  t=%0t LEDG[1] should be on while KEY[1] is pressed", $time);
            end
            for (i = 0; i < 3; i = i + 1) begin   // bounces on release
                KEY[1] = 1'b1; #300;
                KEY[1] = 1'b0; #300;
            end
            KEY[1] = 1'b1;
            #5000;                // 10 bits * 240 ns + debounce + margin
            if (LEDG !== 3'b001) begin
                errors = errors + 1;
                $display("ERROR  t=%0t LEDG=%b (expected 001: byte received)", $time, LEDG);
            end
        end
    endtask

    initial begin
        errors = 0; received = 0;
        KEY      = 2'b10;        // KEY[0] pressed = reset, KEY[1] released
        SW       = 8'b0000_0000;
        RX_SEL   = 1'b0;
        UART_RXD = 1'b1;
        #105 KEY[0] = 1'b1;      // release reset

        press_send(8'b1010_0101);
        press_send(8'b0000_0001);
        press_send(8'b1000_0000);
        press_send(8'b0000_0000);
        press_send(8'b1111_1111);
        press_send(8'b0011_1100);
        press_send(8'b0001_0010);
        press_send(8'b1100_0110);

        if (received != 8) errors = errors + 1;
        $display("UART_tb finished: received=%0d (expected 8) errors=%0d",
                 received, errors);
        $stop;
    end
endmodule
