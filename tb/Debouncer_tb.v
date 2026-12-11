`timescale 1ns/1ns
// Debouncer testbench
//   N = 5 clocks. A press with bounces and a release with bounces
//   must give exactly one rising and one falling edge on out.
module Debouncer_tb;
    parameter N = 5;
    reg     clk, rst, in;
    wire    out;
    reg     out_d;
    integer rises, falls, errors, i;

    Debouncer #(.N(N)) uut (.clk(clk), .rst(rst), .in(in), .out(out));

    initial clk = 1'b0;
    always #10 clk = ~clk;

    always @(posedge clk) begin
        if (out && !out_d) rises = rises + 1;
        if (!out && out_d) falls = falls + 1;
        out_d <= out;
    end

    task bounce;
        input level;
        begin
            for (i = 0; i < 4; i = i + 1) begin
                in = level;  #30;
                in = ~level; #25;
            end
            in = level;
        end
    endtask

    initial begin
        rises = 0; falls = 0; errors = 0; out_d = 1'b0;
        rst = 1'b1; in = 1'b0;
        #45 rst = 1'b0;
        #100;

        bounce(1'b1);
        #(N * 20 * 3);
        if (out !== 1'b1) begin
            errors = errors + 1;
            $display("ERROR  t=%0t out should be 1 after the press", $time);
        end

        bounce(1'b0);
        #(N * 20 * 3);
        if (out !== 1'b0) begin
            errors = errors + 1;
            $display("ERROR  t=%0t out should be 0 after the release", $time);
        end

        // a pulse shorter than N clocks is ignored
        in = 1'b1; #((N - 2) * 20); in = 1'b0;
        #(N * 20 * 3);

        if (rises != 1 || falls != 1) errors = errors + 1;
        $display("Debouncer_tb finished: rises=%0d falls=%0d errors=%0d", rises, falls, errors);
        $stop;
    end
endmodule
