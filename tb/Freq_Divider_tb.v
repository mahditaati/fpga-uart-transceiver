`timescale 1ns/1ns
// ============================================================
// Frequency divider testbench
//   50 MHz input (20 ns). DIV = 20 -> output period must be 400 ns.
// ============================================================
module Freq_Divider_tb;
    reg     clk_in, rst;
    wire    clk_out;
    integer errors, edges;
    time    last_rise, period;

    Freq_Divider #(.DIV(20)) uut (.clk_in(clk_in), .rst(rst), .clk_out(clk_out));

    initial clk_in = 1'b0;
    always #10 clk_in = ~clk_in;

    always @(posedge clk_out) begin
        if (edges > 0) begin
            period = $time - last_rise;
            if (period != 400) begin
                errors = errors + 1;
                $display("ERROR t=%0t period=%0t (expected 400)", $time, period);
            end
            else
                $display("OK    t=%0t period=%0t ns", $time, period);
        end
        last_rise = $time;
        edges     = edges + 1;
    end

    initial begin
        errors = 0; edges = 0; last_rise = 0;
        rst = 1'b1;
        #45 rst = 1'b0;
        #4000;
        $display("Freq_Divider_tb finished: errors = %0d", errors);
        $stop;
    end
endmodule
