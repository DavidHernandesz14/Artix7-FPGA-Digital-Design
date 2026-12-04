`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 10:09:15 AM
// Design Name: 
// Module Name: morse_decoder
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


module morse_decoder(
    input clk, reset_n, b,
    output reg dot, dash, lg, wg
);

    parameter UNIT = 10_000_000;

    reg [27:0] timer = 0;
    reg previous_b = 0;
    reg started = 0;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            timer <= 0;
            previous_b <= 0;
            started <= 0;
            dot <= 0;
            dash <= 0;
            lg <= 0;
            wg <= 0;
        end
        else begin
            dot <= 0;
            dash <= 0;
            lg <= 0;
            wg <= 0;

            previous_b <= b;

            if (b != previous_b) begin
                timer <= 0;

                if (b)
                    started <= 1;
                else if (timer < 3 * UNIT)
                    dot <= 1;
                else
                    dash <= 1;
            end
            else begin
                if (timer < 20 * UNIT)
                    timer <= timer + 1;

                if (!b && started) begin
                    if (timer == 10 * UNIT - 1)
                        lg <= 1;
                    if (timer == 20 * UNIT - 1)
                        wg <= 1;
                end
            end
        end
    end

endmodule
