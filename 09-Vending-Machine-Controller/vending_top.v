`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 12:23:08 PM
// Design Name: 
// Module Name: vending_top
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


module vending_top(
    input clk,
    input btnR, btnC, btnL, btnD,
    output [3:0] led,
    output rgb_r, rgb_g, rgb_b,
    output [6:0] seg,
    output [7:0] an,
    output dp
);

    // Reset button (DOWN)
    wire reset_n;
    assign reset_n = ~btnD;

    // Coin inputs
    wire c5, c10, c25;

    // FSM outputs
    wire dispense;
    wire r5, r10, r20;
    wire [5:0] total;
    wire [4:0] change;

    // RIGHT button = Nickel (5 cents)
    button B0(
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnR),
        .p_edge(c5)
    );

    // CENTER button = Dime (10 cents)
    button B1(
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnC),
        .p_edge(c10)
    );

    // LEFT button = Quarter (25 cents)
    button B2(
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnL),
        .p_edge(c25)
    );

    // Vending Machine FSM
    vending_fsm FSM0(
        .clk(clk),
        .reset_n(reset_n),
        .c5(c5),
        .c10(c10),
        .c25(c25),
        .item_taken(1'b0),
        .dispense(dispense),
        .r5(r5),
        .r10(r10),
        .r20(r20),
        .total(total),
        .change(change)
    );

    // Change LEDs
    assign led[0] = r5;
    assign led[1] = r10;
    assign led[2] = r20;
    assign led[3] = r20;

    // RGB LED16
    // Red = Below 25 cents
    // Green = 25 cents or more
    wire vend_ready;
    assign vend_ready = (total >= 25);

    rgb_driver RGB0(
        .clk(clk),
        .reset_n(reset_n),
        .red_duty(total >= 25 ? 9'd0 : 9'd256),
        .green_duty(total >= 15 ? 9'd256 : 9'd0),
        .blue_duty(9'd0),
        .red_LED(rgb_r),
        .green_LED(rgb_g),
        .blue_LED(rgb_b)
    );

    // Seven-segment display
    seven_seg DISPLAY0(
        .clk(clk),
        .reset_n(reset_n),
        .total(total),
        .change(change),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

endmodule