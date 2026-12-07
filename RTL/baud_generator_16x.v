`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/22/2026 09:02:19 AM
// Design Name: 
// Module Name: baud_generator_16x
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

module baud_generator_16x #(
    parameter integer CLK_FREQ  = 50_000_000,
    parameter  integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,
    output reg baud16_tick
);

    // 16x baud rate
    localparam integer TICK_COUNT =
                    CLK_FREQ / (BAUD_RATE * 16);

    reg [8:0] count;//32bit because of

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            count       <= 9'd0;
            baud16_tick <= 1'b0;
        end

        else begin

            if (count == TICK_COUNT - 1) begin//here tickcount means 325 
                count       <= 8'd0;
                baud16_tick <= 1'b1;
            end

            else begin
                count       <= count + 1'b1;
                baud16_tick <= 1'b0;
            end

        end
    end

endmodule