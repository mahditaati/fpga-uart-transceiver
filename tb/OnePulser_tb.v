`timescale 1ns/1ns
// ============================================================
// One-Pulser testbench
//   send is held high for several clocks (and also for a very
//   short time, and with "bounces" while held). Every press must
//   give exactly ONE valid pulse of one clock width.
// ============================================================
module OnePulser_tb;
    reg     clk, rst, send;
    wire    valid;
    integer pulses, expected, errors;

    OnePulser uut (.clk(clk), .rst(rst), .send(send), .valid(valid));

    initial clk = 1'b0;
    always #10 clk = ~clk;

    // count pulses
    always @(posedge clk)
        if (valid) pulses = pulses + 1;

    // a valid pulse must never be longer than one clock
    reg valid_d;
    always @(posedge clk) begin
        if (valid && valid_d) begin
            errors = errors + 1;
            $display("ERROR t=%0t valid longer than one clock", $time);
        end
        valid_d <= valid;
    end

    task press;               // press for n clocks then release
        input integer n;
        begin
            @(negedge clk) send = 1'b1;
            repeat (n) @(negedge clk);
            send = 1'b0;
            repeat (4) @(negedge clk);
            expected = expected + 1;
        end
    endtask

    initial begin
        pulses = 0; expected = 0; errors = 0; valid_d = 0;
        rst = 1'b1; send = 1'b0;
        repeat (2) @(negedge clk); rst = 1'b0;
        repeat (3) @(negedge clk);

        press(1);             // short press
        press(5);             // long press
        press(12);            // very long press

        // press with bounces while the button is held
        @(negedge clk) send = 1'b1;
        repeat (3) @(negedge clk);
        #3 send = 1'b0; #4 send = 1'b1;     // bounce shorter than a clock
        repeat (3) @(negedge clk);
        send = 1'b0;
        repeat (4) @(negedge clk);
        expected = expected + 1;

        if (pulses != expected) errors = errors + 1;
        $display("OnePulser_tb finished: presses=%0d pulses=%0d errors=%0d",
                 expected, pulses, errors);
        $stop;
    end
endmodule
