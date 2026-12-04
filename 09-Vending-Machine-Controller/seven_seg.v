`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 12:26:39 PM
// Design Name: 
// Module Name: seven_seg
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


module seven_seg(
    input clk, reset_n,
    input [5:0] total,
    input [4:0] change,
    output reg [6:0] seg,
    output reg [7:0] an,
    output dp
);

    reg [17:0] count;
    reg [3:0] digit;
    reg show_digit;

    // Turn decimal point off
    assign dp = 1'b1;

    // Display refresh counter
    always @(posedge clk or negedge reset_n)
    begin
        if (~reset_n)
            count <= 0;
        else
            count <= count + 1;
    end

    // Select which digit to display
    always @(*)
    begin
        an = 8'b11111111;
        digit = 0;
        show_digit = 1;

        case (count[17:15])

            // RIGHT SIDE: Total inserted
            3'd0: begin
                an = 8'b11111110;
                digit = total % 10;
            end

            3'd1: begin
                an = 8'b11111101;
                digit = total / 10;
            end

            // LEFT SIDE: Change due
            3'd6: begin
                an = 8'b10111111;
                digit = change % 10;
            end

            3'd7: begin
                an = 8'b01111111;
                digit = change / 10;
            end

            // Turn off middle digits
            default: show_digit = 0;

        endcase
    end

    // Seven-segment decoder
    always @(*)
    begin
        if (!show_digit)
            seg = 7'b1111111;
        else begin
            case (digit)
                0: seg = 7'b1000000;
                1: seg = 7'b1111001;
                2: seg = 7'b0100100;
                3: seg = 7'b0110000;
                4: seg = 7'b0011001;
                5: seg = 7'b0010010;
                6: seg = 7'b0000010;
                7: seg = 7'b1111000;
                8: seg = 7'b0000000;
                9: seg = 7'b0010000;
                default: seg = 7'b1111111;
            endcase
        end
    end

endmodule