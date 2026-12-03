`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/22/2026 10:22:48 AM
// Design Name: 
// Module Name: even_odd_conseq00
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


module even_odd_conseq00(
input wire clk,
    input wire x,
    output reg y
);

    // State definitions
    localparam S0 = 3'd0,
               S1 = 3'd1,
               S2 = 3'd2,
               S3 = 3'd3,
               S4 = 3'd4,
               S5 = 3'd5;

    reg [2:0] state, next_state;

    initial state = S0;

    // State register
    always @(posedge clk)
        state <= next_state;

    // Next-state logic
    always @(*) begin
        next_state = S0;

        case ({state, x})

            // S0: Even, no 00
            {S0, 1'b0}: next_state = S2;
            {S0, 1'b1}: next_state = S1;

            // S1: Odd, no 00
            {S1, 1'b0}: next_state = S5;
            {S1, 1'b1}: next_state = S0;

            // S2: Even, one zero
            {S2, 1'b0}: next_state = S3;
            {S2, 1'b1}: next_state = S1;

            // S3: Even, 00 detected
            {S3, 1'b0}: next_state = S3;
            {S3, 1'b1}: next_state = S4;

            // S4: Odd, 00 detected
            {S4, 1'b0}: next_state = S4;
            {S4, 1'b1}: next_state = S3;

            // S5: Odd, one zero
            {S5, 1'b0}: next_state = S4;
            {S5, 1'b1}: next_state = S0;

            default: next_state = S0;

        endcase
    end

    // Moore output logic
    always @(*) begin
        case (state)
            S4: y = 1'b1;
            default: y = 1'b0;
        endcase
    end
endmodule