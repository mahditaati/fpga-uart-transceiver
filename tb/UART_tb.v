`timescale 1ns/1ns
// ============================================================
// Full system testbench (OnePulser -> Transmitter -> Receiver)
//   CLOCK_50 = 20 ns, DIV = 12 -> clk_Slow = 240 ns.
//   For each value: set SW[7:0], press KEY0 (active low) for a while,
//   wait for the receiver ready pulse and compare LEDR with SW.
// ============================================================
module UART_tb;
    parameter DIV = 12;
    reg        CLOCK_50, KEY0;
    reg  [7:0] SW;
    reg        rst;
    wire [7:0] LEDR;
    integer    errors, received;

    UART #(.DIV(DIV)) uut (.CLOCK_50(CLOCK_50), .KEY0(KEY0), .SW(SW), .rst(rst), .LEDR(LEDR));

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

    task press_send;
        input [7:0] d;
        begin
            SW = d;
            #1005;
            KEY0 = 1'b0;          // press  (several slow clocks)
            #1600;
            KEY0 = 1'b1;          // release
            #5000;                // 10 bits * 240 ns + margin
        end
    endtask

    initial begin
        errors = 0; received = 0;
        KEY0 = 1'b1;
        SW   = 8'b0000_0000;
        rst  = 1'b1;             // SW9 = reset
        #105 rst = 1'b0;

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
