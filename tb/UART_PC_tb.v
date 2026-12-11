`timescale 1ns/1ns
// Full system testbench for the PC link (DIV = 434 -> 115207 baud)
//   The "PC" side runs at exactly 115200 baud (8681 ns per bit).
//   1. RX_SEL = 0: press KEY[1], the PC must read SW from UART_TXD.
//   2. RX_SEL = 1: the PC sends bytes on UART_RXD, LEDR must show them.
//      A send press in this mode still goes to the PC, not to LEDR.
module UART_PC_tb;
    parameter DIV      = 434;
    parameter DEBOUNCE = 4;
    localparam BIT = 8681;                   // ns per bit at 115200 baud
    reg        CLOCK_50;
    reg  [1:0] KEY;
    reg  [7:0] SW;
    reg        RX_SEL;
    reg        UART_RXD;
    wire       UART_TXD;
    wire [7:0] LEDR;
    wire [2:0] LEDG;
    integer    errors, received, pc_count, pc_bad, i, j;
    reg  [7:0] expected, pc_byte, pc_last;

    UART #(.DIV(DIV), .DEBOUNCE(DEBOUNCE)) uut (
        .CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .RX_SEL(RX_SEL),
        .UART_RXD(UART_RXD), .UART_TXD(UART_TXD), .LEDR(LEDR), .LEDG(LEDG)
    );

    initial CLOCK_50 = 1'b0;
    always #10 CLOCK_50 = ~CLOCK_50;

    wire ready = uut.ready;

    // FPGA receiver output
    always @(posedge CLOCK_50)
        if (ready) begin
            received = received + 1;
            if (LEDR !== expected) begin
                errors = errors + 1;
                $display("ERROR  t=%0t expected=%h LEDR=%h", $time, expected, LEDR);
            end
            else
                $display("OK     t=%0t PC -> FPGA  LEDR=%h", $time, LEDR);
        end

    // PC receiver on UART_TXD
    always begin
        @(negedge UART_TXD);
        #(BIT / 2);
        if (UART_TXD === 1'b0) begin
            for (j = 0; j < 8; j = j + 1) begin
                #(BIT);
                pc_byte[j] = UART_TXD;
            end
            #(BIT);
            if (UART_TXD === 1'b1) begin
                pc_count = pc_count + 1;
                pc_last  = pc_byte;
                $display("OK     t=%0t FPGA -> PC  byte=%h", $time, pc_byte);
            end
            else
                pc_bad = pc_bad + 1;
        end
    end

    task press_send;
        input [7:0] d;
        begin
            SW = d;
            #1000;
            KEY[1] = 1'b0;
            #20000;
            KEY[1] = 1'b1;
            #(12 * BIT);
            if (pc_last !== d) begin
                errors = errors + 1;
                $display("ERROR  t=%0t PC got %h, SW=%h", $time, pc_last, d);
            end
        end
    endtask

    task pc_send;
        input [7:0] d;
        begin
            expected = d;
            UART_RXD = 1'b0; #(BIT);
            for (i = 0; i < 8; i = i + 1) begin
                UART_RXD = d[i]; #(BIT);
            end
            UART_RXD = 1'b1; #(BIT);
            #(BIT);
        end
    endtask

    initial begin
        errors = 0; received = 0; pc_count = 0; pc_bad = 0;
        expected = 8'h00; pc_last = 8'h00;
        KEY      = 2'b10;
        SW       = 8'h00;
        RX_SEL   = 1'b0;
        UART_RXD = 1'b1;
        #105 KEY[0] = 1'b1;
        #1000;

        // FPGA -> PC (the loopback receiver gets the same byte)
        expected = 8'h48; press_send(8'h48);
        expected = 8'h69; press_send(8'h69);
        expected = 8'h00; press_send(8'h00);
        expected = 8'hFF; press_send(8'hFF);

        // PC -> FPGA
        RX_SEL = 1'b1;
        #1000;
        pc_send(8'h55);
        pc_send(8'hA5);
        pc_send(8'h0D);
        pc_send(8'h7E);

        // send button while receiving from the PC: goes to the PC only
        expected = 8'h7E;
        press_send(8'h3C);
        if (LEDR !== 8'h7E) errors = errors + 1;

        if (received != 8) errors = errors + 1;
        if (pc_count != 5 || pc_bad != 0) errors = errors + 1;
        $display("UART_PC_tb finished: PC got %0d bytes, FPGA got %0d bytes (expected 5 and 8) errors=%0d",
                 pc_count, received, errors);
        $stop;
    end
endmodule
