`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/28/2026 10:25:33 PM
// Design Name: 
// Module Name: reg_file_application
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


module reg_file_application(
    input clk,
    input [15:0] sw,
    input btnD,
    output [6:0] sseg,
    output [7:0] an,
    output dp
    );

    wire WE;
    wire [6:0] address_w;
    wire [6:0] address_r;
    wire [3:0] data_r;

    // Clean the down pushbutton
    button btn_down (
        .clk(clk),
        .in(btnD),
        .out(WE)
    );

    // SW15 chooses whether SW10-SW4 are write or read address
    assign address_w = (sw[15] == 1'b0) ? sw[10:4] : 7'b0;
    assign address_r = (sw[15] == 1'b1) ? sw[10:4] : 7'b0;

    // 128 x 4 register file
    reg_file #(
        .N(7),
        .BITS(4)
    ) RF (
        .clk(clk),
        .WE(WE),
        .address_w(address_w),
        .address_r(address_r),
        .data_w(sw[3:0]),
        .data_r(data_r)
    );

    // Display read data
    hex2sseg H0 (
        .hex(data_r),
        .sseg(sseg)
    );

    // Turn on only one seven-segment digit
    assign an = 8'b11111110;

    // Turn decimal point off
    assign dp = 1'b1;

endmodule
