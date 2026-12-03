`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/17/2026 01:28:46 PM
// Design Name: 
// Module Name: simple_calc_first_sseg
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


module simple_calc_first_sseg(
    input [3:0] X,
    input [3:0] Y,
    input [1:0] digit_sel,
    input [1:0] op_sel,

    output [6:0] sseg,
    output [0:7] AN,
    output DP,
    output carry_out,
    output overflow
);

    wire [11:0] bcd_result;
    wire [3:0] selected_digit;
    wire negative;


    simple_calc CALC (
        .x(X),
        .y(Y),
        .op_sel(op_sel),
        .result(bcd_result),
        .negative(negative),
        .carry_out(carry_out),
        .overflow(overflow)
    );


    mux_4x1_nbit #(.N(4)) MUX (
        .w0(bcd_result[3:0]),     // ones
        .w1(bcd_result[7:4]),     // tens
        .w2(bcd_result[11:8]),    // hundreds
        .w3(4'b0000),             // unused
        .s(digit_sel),
        .f(selected_digit)
    );


    first_sseg_driver DRIVER (
        .active_digit({1'b1, digit_sel}),
        .num(selected_digit),
        .DP_ctrl(1'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

endmodule