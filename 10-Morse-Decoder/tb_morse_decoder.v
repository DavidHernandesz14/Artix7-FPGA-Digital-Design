`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 10:23:35 AM
// Design Name: 
// Module Name: tb_morse_decoder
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


module tb_morse_decoder;
 reg clk = 0;
    reg reset_n = 0;
    reg b = 0;

    wire dot, dash, lg, wg;

    morse_decoder #(.UNIT(10)) uut (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    always #5 clk = ~clk;

    initial begin
        #20 reset_n = 1;

        // Test dot
        #20 b = 1;
        #150 b = 0;

        // Test dash
        #100 b = 1;
        #350 b = 0;

        // Wait for letter and word gaps
        #800;

        $finish;
    end
endmodule
