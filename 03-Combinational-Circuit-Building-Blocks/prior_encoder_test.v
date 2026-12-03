`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/21/2026 03:30:35 PM
// Design Name: 
// Module Name: prior_encoder_test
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


module prior_encoder_test(
    input [15:0] sw,
    output [6:0] sseg,
    output [7:0] an,
    output dp
    );
    
    wire [3:0] y;
    
    priority_encoder_generic #(.N(16)) PE(
    .w(sw),
    .z(),
    .y(y)
    );
    
    hex2sseg HEX(
    .hex(y),
    .sseg(sseg)
    );
    
    assign an = 8'b11111110;
    assign dp = 1'b1;
    
endmodule
