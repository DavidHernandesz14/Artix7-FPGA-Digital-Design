`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/22/2026 11:22:07 AM
// Design Name: 
// Module Name: conseq_sequence_tb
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


module conseq_sequence_tb;

    reg clk;
    reg x;
    wire y;

    conseq_sequence test (
        .clk(clk),
        .x(x),
        .y(y)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        x = 0;

        // Test 000
        #10 x = 0;
        #10 x = 0;

        // Test overlapping 00000
        #10 x = 0;
        #10 x = 0;

        // Test 111
        #10 x = 1;
        #10 x = 1;
        #10 x = 1;

        // Test overlapping 11111
        #10 x = 1;
        #10 x = 1;

        // Test alternating inputs
        #10 x = 0;
        #10 x = 1;
        #10 x = 0;
        #10 x = 1;

        #10;
        $finish;
    end

endmodule