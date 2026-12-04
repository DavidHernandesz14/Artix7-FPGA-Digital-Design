`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 12:03:14 PM
// Design Name: 
// Module Name: vending_tb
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


module vending_tb;

reg clk, reset_n;
    reg c5, c10, c25;
    reg item_taken;

    wire dispense;
    wire r5, r10, r20;
    wire [5:0] total;
    wire [4:0] change;

    // Instantiate vending machine FSM
    vending_fsm uut (
        .clk(clk),
        .reset_n(reset_n),
        .c5(c5),
        .c10(c10),
        .c25(c25),
        .item_taken(item_taken),
        .dispense(dispense),
        .r5(r5),
        .r10(r10),
        .r20(r20),
        .total(total),
        .change(change)
    );

    // Clock: 10 ns period
    always #5 clk = ~clk;

    // Insert one coin
    task insert_coin;
        input [1:0] coin;
        begin
            @(negedge clk);

            case (coin)
                0: c5 = 1;
                1: c10 = 1;
                2: c25 = 1;
            endcase

            @(negedge clk);
            c5 = 0;
            c10 = 0;
            c25 = 0;

            @(negedge clk);
        end
    endtask

    // Take item and reset transaction
    task take_item;
        begin
            @(negedge clk);
            item_taken = 1;

            @(negedge clk);
            item_taken = 0;

            @(negedge clk);
        end
    endtask

    initial begin
        clk = 0;
        reset_n = 0;
        c5 = 0;
        c10 = 0;
        c25 = 0;
        item_taken = 0;

        // Release reset
        #12 reset_n = 1;

        // Test 1: 25 cents
        insert_coin(2);
        #10;
        take_item();

        // Test 2: 10 + 10 + 5 = 25
        insert_coin(1);
        insert_coin(1);
        insert_coin(0);
        #10;
        take_item();

        // Test 3: 10 + 10 + 10 = 30
        insert_coin(1);
        insert_coin(1);
        insert_coin(1);
        #10;
        take_item();

        // Test 4: 5 + 25 = 30
        insert_coin(0);
        insert_coin(2);
        #10;
        take_item();

        // Test 5: 10 + 25 = 35
        insert_coin(1);
        insert_coin(2);
        #10;
        take_item();

        // Test 6: 5 + 10 + 25 = 40
        insert_coin(0);
        insert_coin(1);
        insert_coin(2);
        #10;
        take_item();

        // Test 7: 10 + 10 + 25 = 45
        insert_coin(1);
        insert_coin(1);
        insert_coin(2);
        #10;
        take_item();

        #20;
        $finish;
    end

endmodule
