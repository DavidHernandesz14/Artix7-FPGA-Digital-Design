`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/22/2026 11:18:02 AM
// Design Name: 
// Module Name: conseq_sequence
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


module conseq_sequence(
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
               S5 = 3'd5,
               S6 = 3'd6;

    reg [2:0] state, next_state;

    initial state = S0;

    // State register
    always @(posedge clk)
        state <= next_state;

    // Next-state and Mealy output logic
    always @(*) begin
        next_state = S0;
        y = 1'b0;

        case ({state, x})

            // S0: Initial state
            {S0, 1'b0}: next_state = S1;
            {S0, 1'b1}: next_state = S4;

            // S1: Received 0
            {S1, 1'b0}: next_state = S2;
            {S1, 1'b1}: next_state = S4;

            // S2: Received 00
            {S2, 1'b0}: begin
                next_state = S3;  
            end
            {S2, 1'b1}: next_state = S4;

            // S3: Detected 000
            {S3, 1'b0}: begin
                next_state = S3;
                y = 1'b1;  
            end
            {S3, 1'b1}: next_state = S4;

            // S4: Received 1
            {S4, 1'b0}: next_state = S1;
            {S4, 1'b1}: next_state = S5;

            // S5: Received 11
            {S5, 1'b0}: next_state = S1;
            {S5, 1'b1}: begin
                next_state = S6;  
            end

            // S6: Detected 111
            {S6, 1'b0}: next_state = S1;
            {S6, 1'b1}: begin
                next_state = S6;
                y = 1'b1;  
            end

            default: next_state = S0;

        endcase
    end

endmodule
