`timescale 1ns/1ns
// ============================================================
// Receiver testbench
//   Fast clock 50 MHz (20 ns), CLKS_PER_BIT = 12 -> one bit = 240 ns.
//   A behavioural sender puts frames on ser; the received byte
//   (dataout at the ready pulse) is compared with the sent byte.
//   Also checks: a short glitch (false start) and a frame with a
//   bad stop bit must NOT produce ready.
// ============================================================
module Receiver_tb;
    parameter CLKS_PER_BIT = 12;
    localparam BIT = CLKS_PER_BIT * 20;     // ns per bit

    reg        clk, rst, ser;
    wire [7:0] dataout;
    wire       ready;
    integer    errors, received, i;
    reg  [7:0] expected;

    Receiver #(.CLKS_PER_BIT(CLKS_PER_BIT)) uut (
        .clk(clk), .rst(rst), .ser(ser), .dataout(dataout), .ready(ready)
    );

    initial clk = 1'b0;
    always #10 clk = ~clk;

    // check every received byte
    always @(posedge clk)
        if (ready) begin
            received = received + 1;
            if (dataout !== expected) begin
                errors = errors + 1;
                $display("ERROR  t=%0t expected=%b got=%b", $time, expected, dataout);
            end
            else
                $display("OK     t=%0t received=%b (%h)", $time, dataout, dataout);
        end

    task send_frame;
        input [7:0] d;
        input       stop;
        begin
            expected = d;
            ser = 1'b0;  #(BIT);                 // start bit
            for (i = 0; i < 8; i = i + 1) begin   // data, LSB first
                ser = d[i]; #(BIT);
            end
            ser = stop;  #(BIT);                 // stop bit
            ser = 1'b1;  #(BIT);                 // idle
        end
    endtask

    integer before;

    initial begin
        errors = 0; received = 0; expected = 8'h00;
        rst = 1'b1; ser = 1'b1;
        #45 rst = 1'b0;
        #(BIT);

        send_frame(8'b1010_0101, 1'b1);
        send_frame(8'b0000_0001, 1'b1);
        send_frame(8'b1000_0000, 1'b1);
        send_frame(8'b0000_0000, 1'b1);
        send_frame(8'b1111_1111, 1'b1);
        send_frame(8'b0011_1100, 1'b1);
        send_frame(8'b0001_0010, 1'b1);
        send_frame(8'b1100_0110, 1'b1);

        // false start: glitch shorter than half a bit
        before = received;
        ser = 1'b0; #(BIT/4); ser = 1'b1; #(2*BIT);
        if (received != before) begin
            errors = errors + 1;
            $display("ERROR  glitch was accepted as a frame");
        end
        else $display("OK     glitch rejected");

        // bad stop bit -> no ready
        before = received;
        send_frame(8'h5A, 1'b0);
        #(BIT);
        if (received != before) begin
            errors = errors + 1;
            $display("ERROR  frame with bad stop bit was accepted");
        end
        else $display("OK     bad stop bit rejected");

        // a good frame right after -> receiver recovered
        send_frame(8'h3C, 1'b1);

        if (received != 9) errors = errors + 1;
        $display("Receiver_tb finished: received=%0d (expected 9) errors=%0d",
                 received, errors);
        $stop;
    end
endmodule
