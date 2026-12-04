`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2026 03:49:41 PM
// Design Name: 
// Module Name: morse_top_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module morse_top_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg btn = 0;
    reg read_btn = 0;

    wire [6:0] seg;
    wire [7:0] an;
    wire dp;
    wire led_empty;

    integer errors = 0;
    parameter UNIT = 20;

    morse_top uut (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btn),
        .read_btn(read_btn),
        .seg(seg),
        .an(an),
        .dp(dp),
        .led_empty(led_empty)
    );

    defparam uut.M0.UNIT = UNIT;

    always #5 clk = ~clk;

    // Enter a dot
    task send_dot;
        begin
            force uut.b = 1;
            repeat (UNIT) @(negedge clk);
            force uut.b = 0;
            repeat (5*UNIT) @(negedge clk);
        end
    endtask

    // Enter a dash
    task send_dash;
        begin
            force uut.b = 1;
            repeat (5*UNIT) @(negedge clk);
            force uut.b = 0;
            repeat (5*UNIT) @(negedge clk);
        end
    endtask

    // Letter gap
    task letter_gap;
        begin
            repeat (10*UNIT) @(negedge clk);
        end
    endtask

    // Word gap
    task word_gap;
        begin
            repeat (25*UNIT) @(negedge clk);
        end
    endtask

    // Read and verify ASCII values
    task check_ascii;
        input [7:0] expected;
        begin
            @(negedge clk);
            force uut.read_pulse = 1;

            @(posedge clk);
            #1;

            if (uut.fifo_data === expected)
                $display("PASS: ASCII = %h (%c)",
                         uut.fifo_data, uut.fifo_data);
            else begin
                $display("FAIL: Expected %h, Got %h",
                         expected, uut.fifo_data);
                errors = errors + 1;
            end

            @(negedge clk);
            force uut.read_pulse = 0;
        end
    endtask

    initial begin

        force uut.b = 0;
        force uut.read_pulse = 0;

        repeat (10) @(negedge clk);
        reset_n = 1;
        repeat (30) @(negedge clk);

        // Test 1: Letter e
        $display("TEST 1: e");

        send_dot;
        word_gap;

        check_ascii(8'h65);
        check_ascii(8'h20);

        // Test 2: Letter m
        $display("TEST 2: m");

        send_dash;
        send_dash;
        word_gap;

        check_ascii(8'h6D);
        check_ascii(8'h20);

        // Test 3: Letter a
        $display("TEST 3: a");

        send_dot;
        send_dash;
        word_gap;

        check_ascii(8'h61);
        check_ascii(8'h20);

        // Test 4: Word sos
        $display("TEST 4: sos");

        // s
        send_dot;
        send_dot;
        send_dot;
        letter_gap;

        // o
        send_dash;
        send_dash;
        send_dash;
        letter_gap;

        // s
        send_dot;
        send_dot;
        send_dot;
        word_gap;

        check_ascii(8'h73);
        check_ascii(8'h6F);
        check_ascii(8'h73);
        check_ascii(8'h20);

        repeat (10) @(negedge clk);

        if (led_empty)
            $display("PASS: FIFO is empty");
        else begin
            $display("FAIL: FIFO is not empty");
            errors = errors + 1;
        end

        $display("TEST COMPLETE: %0d errors", errors);
        $finish;

    end

endmodule