`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 10:37:59 AM
// Design Name: 
// Module Name: shift_register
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


module shift_register(
    input clk,  //register updates on rising clock edge
    input reset_n, // when 0, the register clears
    input clear,
    input shift,    //Controls whether the register shifts, shift = 1: Move the bits and insert a new bit, Shift = 0: Keep the stored value
    input SI,       //Serial Inout, the new bit being added. Dot--> SI = 0 | Dash --> SI = 1
    output reg[4:0] Q   //creates the five-bit register output Q
    );
    
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)   //When the reset is activated, clear the register to 00000
            Q <= 5'b00000;
        else if(clear)
            Q <= 5'b00000;            
        else if (shift) //Only shift when shift = 1
            Q <= {Q[3:0], SI};  //Takes lower 4 bits of the current register and adds SI as the new rightmost bit
    end

    
endmodule
