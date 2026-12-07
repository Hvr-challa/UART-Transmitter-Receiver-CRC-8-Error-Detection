`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/22/2026 09:19:05 AM
// Design Name: 
// Module Name: uart_top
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

/*module uart_top(
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,

    output wire tx,
    output wire [7:0] rx_data,
    output wire data_valid,
    output wire frame_error,
    output wire tx_busy
);

    wire baud16_tick;
    wire rx_delayed;

    // Baud generator
    baud_generator_16x #(
        .CLK_FREQ(50_000_000),
        .BAUD_RATE(9600)
    ) baud_gen (
        .clk(clk),
        .rst(rst),
        .baud16_tick(baud16_tick)
    );

    // UART Transmitter
    uart_transmitter tx_unit (
        .clk(clk),
        .reset(rst),
        .baud16_tick(baud16_tick),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx(tx),
        .tx_busy(tx_busy)
    );
    assign #1000  rx_delayed = tx;

    // UART Receiver
    uart_receiver rx_unit (
        .clk(clk),
        .rst(rst),
        .rx(rx_delayed),                 // Loopback
        .baud16_tick(baud16_tick),
        .rx_data(rx_data),
        .data_valid(data_valid),
        .frame_error(frame_error)
    );

endmodule*/

//`timescale 1ns / 1ps

module uart_top(
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,

    output wire tx,
    output wire [7:0] rx_data,
    output wire data_valid,
    output wire frame_error,
    output wire crc_error,      // --- NEW: CRC Error Output ---
    output wire tx_busy
);

    wire baud16_tick;
    wire rx_delayed;

    // Baud generator
    baud_generator_16x #(
        .CLK_FREQ(50_000_000),
        .BAUD_RATE(9600)
    ) baud_gen (
        .clk(clk),
        .rst(rst),
        .baud16_tick(baud16_tick)
    );

    // UART Transmitter
    uart_transmitter tx_unit (
        .clk(clk),
        .reset(rst),
        .baud16_tick(baud16_tick),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx(tx),
        .tx_busy(tx_busy)
    );
    assign #1000  rx_delayed = tx;

    // UART Receiver
    uart_receiver rx_unit (
        .clk(clk),
        .rst(rst),
        .rx(rx_delayed),                 // Loopback
        .baud16_tick(baud16_tick),
        .rx_data(rx_data),
        .data_valid(data_valid),
        .frame_error(frame_error),
        .crc_error(crc_error)            // --- NEW: Connected CRC Error ---
    );

endmodule