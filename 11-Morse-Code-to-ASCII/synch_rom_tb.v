`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2026 03:00:10 PM
// Design Name: 
// Module Name: synch_rom_tb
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


module synch_rom_tb;

    reg clk = 0;
    reg [7:0] addr;
    wire [7:0] data;
    integer errors = 0;

    synch_rom uut (
        .clk(clk),
        .addr(addr),
        .data(data)
    );

    always #5 clk = ~clk;

    task check;
        input [7:0] address;
        input [7:0] expected;
        begin
            @(negedge clk);
            addr = address;
            @(posedge clk);
            #1;

            if (data === expected)
                $display("PASS: addr=%h data=%h", addr, data);
            else begin
                $display("FAIL: addr=%h expected=%h got=%h",
                         addr, expected, data);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        addr = 0;

        check(8'h20, 8'h45); // E
        check(8'h21, 8'h54); // T
        check(8'h41, 8'h41); // A
        check(8'h88, 8'h42); // B
        check(8'h8A, 8'h43); // C
        check(8'h60, 8'h53); // S
        check(8'h67, 8'h4F); // O
        check(8'hBF, 8'h30); // 0
        check(8'hA0, 8'h35); // 5
        check(8'h70, 8'h20); // Space
        check(8'h00, 8'h00); // Unused

        $display("TEST COMPLETE: %0d errors", errors);
        $finish;
    end

endmodule
