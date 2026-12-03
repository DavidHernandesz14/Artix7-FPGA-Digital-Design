`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/21/2026 04:28:56 PM
// Design Name: 
// Module Name: first_sseg_driver_test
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


module first_sseg_driver_test(
    input [2:0] X,
    output [6:0] sseg,
    output [0:7] AN,
    output DP
    );
    
    first_sseg_driver DRIVER(
    .active_digit(X),
    .num({1'b0, X}),
    .DP_ctrl(1'b0),
    .sseg(sseg),
    .AN(AN),
    .DP(DP)
    );
    
endmodule
