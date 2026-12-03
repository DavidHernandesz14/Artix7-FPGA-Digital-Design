`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/28/2026 11:27:41 PM
// Design Name: 
// Module Name: accumulator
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


module accumulator(
    input clk,
    input [3:0] sw,
    input add_n,
    input btnD,
    input reset_n,
    output [6:0] sseg,
    output [7:0] an,
    output dp
    );

    wire load;
    wire [3:0] acc_value;
    wire [3:0] result;
    wire c_out;
    wire overflow;

    button btn_down (
        .clk(clk),
        .in(btnD),
        .out(load)
    );

    adder_subtractor #(
        .n(4)
    ) add_sub (
        .x(acc_value),
        .y(sw),
        .add_n(add_n),
        .s(result),
        .c_out(c_out),
        .overflow(overflow)
    );

    simple_register_load #(
        .N(4)
    ) acc_reg (
        .clk(clk),
        .load(load),
        .reset_n(reset_n),
        .I(result),
        .Q(acc_value)
    );

    hex2sseg display (
        .hex(acc_value),
        .sseg(sseg)
    );

    assign an = 8'b11111110;
    assign dp = 1'b1;

endmodule
