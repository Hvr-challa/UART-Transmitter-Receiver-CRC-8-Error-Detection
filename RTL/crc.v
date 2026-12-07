`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 07:01:20 PM
// Design Name: 
// Module Name: crc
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


module crc8_engine(
    input  wire [7:0] crc_in,
    input  wire [7:0] data_in,
    output reg  [7:0] crc_out
);
    integer i;
    reg [7:0] crc_temp;

    always @(*) begin
        crc_temp = crc_in ^ data_in;
        for (i = 0; i < 8; i = i + 1) begin
            if (crc_temp[7])
                crc_temp = (crc_temp << 1) ^ 8'h07; // Polynomial: x^8 + x^2 + x + 1
            else
                crc_temp = (crc_temp << 1);
        end
        crc_out = crc_temp;
    end
endmodule