`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/22/2026 10:30:10 AM
// Design Name: 
// Module Name: even_odd_conseq00_tb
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


module even_odd_conseq00_tb;
    reg clk;
    reg x;
    wire y;

    even_odd_conseq00 test (
        .clk(clk),
        .x(x),
        .y(y)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // Send one bit per clock cycle
    task send_bit(input bit_value);
        begin
            @(negedge clk);
            x = bit_value;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        x = 0;

        // Test 1: Odd 1s, but no 00
        send_bit(1);
        send_bit(0);
        send_bit(1);
        send_bit(0);
        send_bit(1);

        // Test 2: Detect two consecutive zeros
        send_bit(0);
        send_bit(0);

        // Test 3: Change parity after 00
        send_bit(1);
        send_bit(1);

        // Test 4: Additional zeros
        send_bit(0);
        send_bit(0);
        send_bit(0);

        // Test 5: Toggle parity again
        send_bit(1);
        send_bit(0);
        send_bit(0);
        send_bit(0);

        #10;
        $finish;
    end

endmodule
