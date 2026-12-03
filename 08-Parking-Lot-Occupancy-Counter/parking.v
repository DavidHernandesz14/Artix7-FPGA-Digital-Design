`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/29/2026 10:30:18 AM
// Design Name: 
// Module Name: parking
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


module parking(
    input clk,
    input reset,
    input btnA,
    input btnB,
    output [6:0] seg,
    output [7:0] an
);

wire a, b;
wire car_enter, car_exit;
wire reset_n;
wire enable, up;
wire [3:0] count;

assign reset_n = ~reset;

// Professor's Debouncers
debouncer_delayed DB_A (
    .clk(clk),
    .reset_n(reset_n),
    .noisy(btnA),
    .debounced(a)
);

debouncer_delayed DB_B (
    .clk(clk),
    .reset_n(reset_n),
    .noisy(btnB),
    .debounced(b)
);

// Our Parking FSM
parking_fsm FSM (
    .clk(clk),
    .reset(reset),
    .a(a),
    .b(b),
    .car_enter(car_enter),
    .car_exit(car_exit)
);

// Counter Controls
assign up = car_enter;
assign enable = (car_enter && !car_exit && count < 9) ||
                (car_exit && !car_enter && count > 0);

// Professor's Up/Down Counter
udl_counter #(.BITS(4)) COUNTER (
    .clk(clk),
    .reset_n(reset_n),
    .enable(enable),
    .up(up),
    .load(1'b0),
    .D(4'b0000),
    .Q(count)
);

// Seven-Segment Display
seven_seg DISPLAY (
    .num(count),
    .seg(seg)
);

assign an = 8'b11111110;

endmodule
