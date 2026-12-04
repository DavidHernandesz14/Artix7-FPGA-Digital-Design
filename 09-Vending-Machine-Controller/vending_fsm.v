`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 11:44:49 AM
// Design Name: 
// Module Name: vending_fsm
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


module vending_fsm(
    input clk, reset_n,
    input c5, c10, c25,
    input item_taken,
    output dispense,
    output r5, r10, r20,
    output [5:0] total,
    output [4:0] change
    );

    // State declarations
    reg [2:0] state_reg, state_next;

    parameter S0 = 0,
              S5 = 1,
              S10 = 2,
              S15 = 3,
              S20 = 4,
              S_VEND = 5;

    // Sequential state register
    always @(posedge clk, negedge reset_n)
    begin
        if (~reset_n)
            state_reg <= S0;
        else
            state_reg <= state_next;
    end
    
     // Next-state logic
    always @(*)
    begin
        state_next = state_reg;

        case (state_reg)

            S0: begin
                if (c5)
                    state_next = S5;
                else if (c10)
                    state_next = S10;
                else if (c25)
                    state_next = S_VEND;
            end

            S5: begin
                if (c5)
                    state_next = S10;
                else if (c10)
                    state_next = S15;
                else if (c25)
                    state_next = S_VEND;
            end

            S10: begin
                if (c5)
                    state_next = S15;
                else if (c10)
                    state_next = S20;
                else if (c25)
                    state_next = S_VEND;
            end

            S15: begin
                if (c5)
                    state_next = S20;
                else if (c10 || c25)
                    state_next = S_VEND;
            end

            S20: begin
                if (c5 || c10 || c25)
                    state_next = S_VEND;
            end

            S_VEND: begin
                if (item_taken)
                    state_next = S0;
            end

            default: state_next = S0;

        endcase
    end
    
    reg [5:0] total_reg;

    assign total = total_reg;
   
    // Track total money inserted
    always @(posedge clk or negedge reset_n)
    begin
        if (~reset_n)
            total_reg <= 0;

        else if (state_reg == S_VEND) begin
            if (item_taken)
                total_reg <= 0;
        end

        else begin
            if (c5)
                total_reg <= total_reg + 5;
            else if (c10)
                total_reg <= total_reg + 10;
            else if (c25)
                total_reg <= total_reg + 25;
        end
    end
    
    
    // Calculate change
    assign change = (state_reg == S_VEND) ?
                    total_reg - 25 : 0;
    
    // Output logic
    assign dispense = (state_reg == S_VEND);

    assign r5  = (change == 5 || change == 15);
    assign r10 = (change == 10 || change == 15);
    assign r20 = (change == 20);
    
endmodule
