`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 10:55:17 AM
// Design Name: 
// Module Name: sseg_display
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


module sseg_display(
    input clk,
    input [7:0] ascii,
    output reg [6:0] seg,
    output reg [7:0] an,
    output dp
);

    reg [16:0] timer = 0;
    reg [3:0] number;

    always @(posedge clk)
        timer <= timer + 1;

    // Select the two rightmost digits
    always @(*) begin
        an = 8'b11111111;

        if (timer[16]) begin
            an = 8'b11111110;
            number = ascii[3:0];
        end
        else begin
            an = 8'b11111101;
            number = ascii[7:4];
        end
    end

    // Hexadecimal seven-segment decoder
    always @(*) begin
        case (number)
            4'h0: seg = 7'b0000001;
            4'h1: seg = 7'b1001111;
            4'h2: seg = 7'b0010010;
            4'h3: seg = 7'b0000110;
            4'h4: seg = 7'b1001100;
            4'h5: seg = 7'b0100100;
            4'h6: seg = 7'b0100000;
            4'h7: seg = 7'b0001111;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0000100;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b1100000;
            4'hC: seg = 7'b0110001;
            4'hD: seg = 7'b1000010;
            4'hE: seg = 7'b0110000;
            4'hF: seg = 7'b0111000;
            default: seg = 7'b1111111;
        endcase
    end

    assign dp = 1'b1;

endmodule