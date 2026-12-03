`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/21/2026 10:31:10 PM
// Design Name: 
// Module Name: dual_sequence_detector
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


module dual_sequence_detector(
 input wire clk,
    input wire x,
    output reg y
);

    // States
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

    // Next-state and output logic
    always @(*) begin
        next_state = state;
        y = 1'b0;

        case ({state, x})

            {S0, 1'b0}: next_state = S1;
            {S0, 1'b1}: next_state = S4;

            {S1, 1'b0}: next_state = S1;
            {S1, 1'b1}: next_state = S2;

            {S2, 1'b0}: begin
                next_state = S3;
                y = 1'b1;  // 010
            end
            {S2, 1'b1}: next_state = S4;

            {S3, 1'b0}: next_state = S5;
            {S3, 1'b1}: next_state = S2;

            {S4, 1'b0}: next_state = S3;
            {S4, 1'b1}: next_state = S4;

            {S5, 1'b0}: next_state = S1;
            {S5, 1'b1}: begin
                next_state = S2;
                y = 1'b1;  // 1001
            end

            default: next_state = S0;

        endcase
    end
endmodule
