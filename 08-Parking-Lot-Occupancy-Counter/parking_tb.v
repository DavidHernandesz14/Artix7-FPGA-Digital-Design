`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/29/2026 10:39:08 AM
// Design Name: 
// Module Name: parking_tb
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


module parking_tb;
reg clk = 0, reset = 0, a = 0, b = 0;
wire [7:0] count;

always #5 clk = ~clk;

parking uut (clk, reset, a, b, count);

initial begin
    reset = 1; #10;
    reset = 0; #10;

    // Car enters
    {a,b} = 2'b10; #10;
    {a,b} = 2'b11; #10;
    {a,b} = 2'b01; #10;
    {a,b} = 2'b00; #20;

    // Car exits
    {a,b} = 2'b01; #10;
    {a,b} = 2'b11; #10;
    {a,b} = 2'b10; #10;
    {a,b} = 2'b00; #20;

    #10;
    $finish;
end
endmodule
