`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/21/2026 04:21:10 PM
// Design Name: 
// Module Name: first_sseg_driver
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


module first_sseg_driver(
    input [2:0] active_digit,
    input [3:0] num, 
    input DP_ctrl,
    output [6:0] sseg, 
    output [0:7] AN, 
    output DP
    );
    
    wire [0:7] digit;
    
    decoder_generic DEC(
    .w(active_digit), 
    .en(1'b1),
    .y(digit)
    );
    
    hex2sseg HEX(
    .hex(num),
    .sseg(sseg)
    );
    
    assign AN = ~digit;
    assign DP = ~DP_ctrl;
endmodule
