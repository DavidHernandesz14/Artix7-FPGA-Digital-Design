`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/29/2026 09:56:26 AM
// Design Name: 
// Module Name: parking_fsm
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


module parking_fsm(
    input clk,
    input reset,
    input a,
    input b,
    output reg car_enter,
    output reg car_exit
);

    reg [3:0] state, next_state;

    parameter S0 = 4'd0,
              S1 = 4'd1,
              S2 = 4'd2,
              S3 = 4'd3,
              S4 = 4'd4,
              S5 = 4'd5,
              S6 = 4'd6,
              S7 = 4'd7,
              S8 = 4'd8;
     
     always @(posedge clk or posedge reset) begin
        if(reset)
            state <= S0;
        else
            state <= next_state;
     end            
//////////////////////Transition of states logic/////////////////////////////          
     always @(*) begin
        next_state = state;
        
        case(state)
        S0: begin
            case ({a,b})
                2'b00: next_state = S0;
                2'b10: next_state = S1;
                2'b01: next_state = S4;
                2'b11: next_state = S0;
            endcase
        end

        S1: begin
            case ({a,b})
                2'b00: next_state = S0;
                2'b01: next_state = S0;
                2'b10: next_state = S1;
                2'b11: next_state = S2;
            endcase
        end

        S2: begin
            case ({a,b})
                2'b00: next_state = S0;
                2'b01: next_state = S3;
                2'b10: next_state = S1;
                2'b11: next_state = S2;
            endcase
        end

        S3: begin
            case ({a,b})
                2'b00: next_state = S7;
                2'b01: next_state = S3;
                2'b10: next_state = S0;
                2'b11: next_state = S2;
            endcase
        end

        S4: begin
            case ({a,b})
                2'b00: next_state = S0;
                2'b01: next_state = S4;
                2'b10: next_state = S0;
                2'b11: next_state = S5;
            endcase
        end

        S5: begin
            case ({a,b})
                2'b00: next_state = S0;
                2'b01: next_state = S4;
                2'b10: next_state = S6;
                2'b11: next_state = S5;
            endcase
        end

        S6: begin
            case ({a,b})
                2'b00: next_state = S8;
                2'b01: next_state = S0;
                2'b10: next_state = S6;
                2'b11: next_state = S5;
            endcase
        end

        S7: next_state = S0;

        S8: next_state = S0;

        default: next_state = S0;

    endcase
end

/////////////////Moore output Logic///////////////////////
        always@(*) begin
            car_enter = 0;
            car_exit = 0;
            
            case(state)
                S7: car_enter = 1;
                S8: car_exit = 1;
                default: begin
                    car_enter = 0;
                    car_exit=0;
                end
            endcase
         end   
endmodule
