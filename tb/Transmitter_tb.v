`timescale 1ns/1ns
// ============================================================
// Transmitter testbench
//   clk period 20 ns. For every vector: put data, give a one-clock
//   valid pulse, then sample ser in the middle of each bit (negedge)
//   into got[k]. got must equal {1'b1, data, 1'b0}.
//   Expected: errors = 0 , got = 34a 202 300 200 3fe 278 224 38c
// ============================================================
module Transmitter_tb;
    reg        clk, rst, valid;
    reg  [7:0] data;
    wire       ser;
    integer    errors, k;
    reg  [9:0] got;

    Transmitter uut (
        .clk(clk), .rst(rst), .valid(valid), .data(data), .ser(ser)
    );

    initial clk = 1'b0;
    always #10 clk = ~clk;

    task send_check;
        input [7:0] d;
        begin
            data = d;
            @(negedge clk) valid = 1'b1;
            @(negedge clk) valid = 1'b0;
            @(negedge clk);
            for (k = 0; k < 10; k = k + 1) begin
                got[k] = ser;                // middle of the bit
                @(negedge clk);
            end
            if (got !== {1'b1, d, 1'b0}) begin
                errors = errors + 1;
                $display("ERROR  t=%0t data=%b expected=%h got=%h",
                         $time, d, {1'b1, d, 1'b0}, got);
            end
            else
                $display("OK     t=%0t data=%b frame=%h", $time, d, got);
            repeat (3) @(negedge clk);
        end
    endtask

    initial begin
        errors = 0;
        rst    = 1'b1;
        valid  = 1'b0;
        data   = 8'b0000_0000;
        repeat (2) @(negedge clk);  rst = 1'b0;   // t = 40 ns
        repeat (5) @(negedge clk);                  // t = 140 ns
        send_check(8'b1010_0101);
        send_check(8'b0000_0001);
        send_check(8'b1000_0000);
        send_check(8'b0000_0000);
        send_check(8'b1111_1111);
        send_check(8'b0011_1100);
        send_check(8'b0001_0010);
        send_check(8'b1100_0110);
        $display("Transmitter_tb finished: errors = %0d", errors);
        $stop;
    end
endmodule
