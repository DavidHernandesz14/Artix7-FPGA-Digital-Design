`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/22/2026 09:43:06 AM
// Design Name: 
// Module Name: dual_sequence_detector_tb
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


module dual_sequence_detector_tb;
    reg clk;
    reg x;
    wire y;

    dual_sequence_detector test (
        .clk(clk),
        .x(x),
        .y(y)
    );

    // Clock period = 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // Send one input bit per clock cycle
    task send_bit(input bit_value);
        begin
            @(negedge clk);
            x = bit_value;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        x = 0;

        // Test sequence 010
        send_bit(0);
        send_bit(1);
        send_bit(0);

        // Test sequence 1001
        send_bit(1);
        send_bit(0);
        send_bit(0);
        send_bit(1);

        // Test overlapping sequences
        send_bit(0);
        send_bit(1);
        send_bit(0);
        send_bit(0);
        send_bit(1);

        #10;
        $finish;
    end

endmodule
