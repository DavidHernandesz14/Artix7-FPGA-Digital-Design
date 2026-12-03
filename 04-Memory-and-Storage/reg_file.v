`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/28/2026 10:20:26 PM
// Design Name: 
// Module Name: reg_file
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


module reg_file
    #(
        parameter N = 3,
        parameter BITS = 4
    )(
        input clk,
        input WE,
        input [N-1:0] address_w,
        input [N-1:0] address_r,
        input [BITS-1:0] data_w,
        output wire [BITS-1:0] data_r
    );

    wire [0:(2**N)-1] write_select;
    wire [0:(2**N)-1] read_select;
    wire [BITS-1:0] reg_out [0:(2**N)-1];

    decoder_generic #(.N(N)) write_decoder (
        .w(address_w),
        .en(WE),
        .y(write_select)
    );

    decoder_generic #(.N(N)) read_decoder (
        .w(address_r),
        .en(1'b1),
        .y(read_select)
    );

    genvar i;

    generate
        for (i = 0; i < 2**N; i = i + 1) begin

            simple_register_load #(.N(BITS)) reg_inst (
                .clk(clk),
                .load(write_select[i]),
                .I(data_w),
                .Q(reg_out[i])
            );

            assign data_r = read_select[i] ? reg_out[i] : {BITS{1'bz}};

        end
    endgenerate

endmodule
