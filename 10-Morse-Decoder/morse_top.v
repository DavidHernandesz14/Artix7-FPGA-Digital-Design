`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 10:51:59 AM
// Design Name: 
// Module Name: morse_top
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


module morse_top(
    input clk,
    input reset_n,
    input btn,
    input read_btn,
    output [6:0] seg,
    output [7:0] an,
    output dp,
    output led_empty
);

    wire b;
    wire dot, dash, lg, wg;
    wire shift, clear;
    wire [4:0] morse_bits;
    wire [2:0] count;

    wire [7:0] rom_addr;
    wire [7:0] rom_data;
    wire [7:0] fifo_data;
    wire full, empty;
    wire we, re;
    wire read_pulse;

    reg lg_delayed;
    reg wg_delayed;

    // Morse input button
    button B0 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btn),
        .debounced(b),
        .p_edge(),
        .n_edge(),
        ._edge()
    );

    // FIFO read button
    button B1 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(read_btn),
        .debounced(),
        .p_edge(read_pulse),
        .n_edge(),
        ._edge()
    );

    // Morse decoder
    morse_decoder M0 (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    assign shift = dot | dash;
    assign clear = lg | wg;

    // Store Morse symbols
    shift_register S0 (
        .clk(clk),
        .reset_n(reset_n),
        .clear(clear),
        .shift(shift),
        .SI(dash),
        .Q(morse_bits)
    );

    // Count Morse symbols
    udl_counter #(.BITS(3)) C0 (
        .clk(clk),
        .reset_n(reset_n),
        .enable(shift | clear),
        .up(1'b1),
        .load(clear | (count == 3'd5)),
        .D(3'b000),
        .Q(count)
    );

    // ROM address multiplexer
    assign rom_addr = wg ? 8'hE0 :
                      {count, morse_bits};

    // Delay gap signals for synchronous ROM
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            lg_delayed <= 0;
            wg_delayed <= 0;
        end
        else begin
            lg_delayed <= lg && (count != 0);
            wg_delayed <= wg;
        end
    end

    // Morse-to-ASCII ROM
    synch_rom R0 (
        .clk(clk),
        .addr(rom_addr),
        .data(rom_data)
    );

    // FIFO control
    assign we = reset_n & ~full &
                (lg_delayed | wg_delayed);

    assign re = reset_n & ~empty & read_pulse;

    // FIFO buffer
    fifo_generator_0 F0 (
        .clk(clk),
        .srst(~reset_n),
        .din(rom_data),
        .wr_en(we),
        .rd_en(re),
        .dout(fifo_data),
        .full(full),
        .empty(empty)
    );

    // ASCII display
    sseg_display D0 (
        .clk(clk),
        .ascii(fifo_data),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

    assign led_empty = empty;

endmodule
