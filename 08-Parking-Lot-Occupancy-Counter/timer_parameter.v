`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/29/2026 01:35:36 PM
// Design Name: 
// Module Name: timer_parameter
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


module timer_parameter
#(parameter FINAL_VALUE = 1999999)(
    input clk,
    input reset_n,
    input enable,
    output done
);

reg [31:0] count;

always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        count <= 0;
    else if (enable && !done)
        count <= count + 1;
end

assign done = (count == FINAL_VALUE);

endmodule