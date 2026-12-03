`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/15/2026 02:45:48 PM
// Design Name: 
// Module Name: stopwatch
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


module stopwatch(
    input clk,
    input btnC,
    input btnCpuReset,
    output [6:0] seg,
    output [7:0] an,
    output dp
);

wire reset_n = btnCpuReset;

wire timer_done;
wire tick_100th = timer_done & running;

timer_parameter #(
    .FINAL_VALUE(999999)
) timer_100th (
    .clk(clk),
    .reset_n(reset_n),
    .enable(running),
    .done(timer_done)
);

// Hundredths of a second (00-99)
wire [3:0] ff_ones;
wire [3:0] ff_tens;

wire ff_ones_done;
wire ff_tens_done;

// Ones digit (0-9)
BCD_counter FF0 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(tick_100th),
    .done(ff_ones_done),
    .Q(ff_ones)
);

// Tens digit (0-9)
BCD_counter FF1 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(tick_100th & ff_ones_done),
    .done(ff_tens_done),
    .Q(ff_tens)
);

// Signal when hundredths reach 99
wire ff_done = tick_100th & ff_ones_done & ff_tens_done;

// Seconds counter (00-59)
wire [3:0] ss_ones;
reg [3:0] ss_tens;

wire ss_ones_done;

// Ones digit (0-9)
BCD_counter SS0 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(ff_done),
    .done(ss_ones_done),
    .Q(ss_ones)
);

// Tens digit (0-5)
always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        ss_tens <= 0;
    else if (ff_done && ss_ones_done) begin
        if (ss_tens == 5)
            ss_tens <= 0;
        else
            ss_tens <= ss_tens + 1;
    end
end

// Signal to increase minutes after 59 seconds
wire ss_done = ff_done && ss_ones_done && (ss_tens == 5);

// Minutes counter (00-59)
wire [3:0] mm_ones;
reg [3:0] mm_tens;

wire mm_ones_done;

// Ones digit (0-9)
BCD_counter MM0 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(ss_done),
    .done(mm_ones_done),
    .Q(mm_ones)
);

// Tens digit (0-5)
always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        mm_tens <= 0;
    else if (ss_done && mm_ones_done) begin
        if (mm_tens == 5)
            mm_tens <= 0;
        else
            mm_tens <= mm_tens + 1;
    end
end

// Start / Pause / Continue button
wire btn_pressed;
reg running;

// Professor's Button Model
button BTN0 (
    .clk(clk),
    .in(btnC),
    .out(btn_pressed)
);

// Toggle running state
always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        running <= 1'b0;
    else if (btn_pressed)
        running <= ~running;
end

// Seven-segment display multiplexing
reg [19:0] refresh_counter = 0;

always @(posedge clk)
    refresh_counter <= refresh_counter + 1;

// Select which digit to display
wire [2:0] digit_select = refresh_counter[18:16];

reg [3:0] display_digit;
reg [7:0] an_reg;
reg dp_reg;

always @(*) begin
    an_reg = 8'b11111111;
    display_digit = 4'd0;
    dp_reg = 1'b1;

    case (digit_select)
        3'd0: begin
            an_reg = 8'b11111110;
            display_digit = ff_ones;
        end

        3'd1: begin
            an_reg = 8'b11111101;
            display_digit = ff_tens;
        end

        3'd2: begin
            an_reg = 8'b11111011;
            display_digit = ss_ones;
            dp_reg = 1'b0;
        end

        3'd3: begin
            an_reg = 8'b11110111;
            display_digit = ss_tens;
        end

        3'd4: begin
            an_reg = 8'b11101111;
            display_digit = mm_ones;
            dp_reg = 1'b0;
        end

        3'd5: begin
            an_reg = 8'b11011111;
            display_digit = mm_tens;
        end

        default: begin
            an_reg = 8'b11111111;
            dp_reg = 1'b1;
        end
    endcase
end

// Connect the seven-segment decoder
sseg_decoder DISPLAY (
    .digit(display_digit),
    .seg(seg)
);

// Connect outputs
assign an = an_reg;
assign dp = dp_reg;

endmodule