`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2026 03:27:27 PM
// Design Name: 
// Module Name: fifo_tb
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


module fifo_tb;

    reg clk = 0;
    reg srst = 1;
    reg [7:0] din = 0;
    reg wr_en = 0;
    reg rd_en = 0;

    wire [7:0] dout;
    wire full;
    wire empty;

    integer errors = 0;

    fifo_generator_0 uut (
        .clk(clk),
        .srst(srst),
        .din(din),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    always #5 clk = ~clk;

    task push;
        input [7:0] value;
        begin
            @(negedge clk);
            din = value;
            wr_en = 1;
            @(negedge clk);
            wr_en = 0;
            $display("PUSH: %h", value);
        end
    endtask

    task pop;
        input [7:0] expected;
        begin
            @(negedge clk);
            rd_en = 1;
            @(posedge clk);
            #1;

            if (dout === expected)
                $display("PASS: POP %h", dout);
            else begin
                $display("FAIL: Expected %h, Got %h",
                         expected, dout);
                errors = errors + 1;
            end

            @(negedge clk);
            rd_en = 0;
        end
    endtask

    initial begin

        repeat (10) @(negedge clk);
        srst = 0;
        repeat (20) @(negedge clk);

        push(8'h48); // H
        push(8'h45); // E
        push(8'h4C); // L
        push(8'h4C); // L
        push(8'h4F); // O
        push(8'h20); // Space

        repeat (5) @(negedge clk);

        pop(8'h48);
        pop(8'h45);
        pop(8'h4C);
        pop(8'h4C);
        pop(8'h4F);
        pop(8'h20);

        repeat (5) @(negedge clk);

        if (empty)
            $display("PASS: FIFO is empty");
        else begin
            $display("FAIL: FIFO is not empty");
            errors = errors + 1;
        end

        $display("TEST COMPLETE: %0d errors", errors);
        $finish;

    end

endmodule
