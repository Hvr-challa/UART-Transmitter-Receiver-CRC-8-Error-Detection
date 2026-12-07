`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/22/2026 09:05:06 AM
// Design Name: 
// Module Name: uart_rx_16x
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

`timescale 1ns / 1ps

module uart_receiver(
  input wire clk,
  input wire rst,
  input wire rx,
  input wire baud16_tick,
  output reg [7:0] rx_data,
  output reg data_valid,
  output reg frame_error,
  output reg crc_error       // --- NEW: CRC Error Output ---
);

  localparam IDLE        = 2'b00;// wait for start bit
  localparam START_CHECK = 2'b01;//confirm the start bit
  localparam DATA        = 2'b10;//receive the 8 data bits
  localparam STOP        = 2'b11;//it checks the stop bit
  

  reg [1:0] state;
  reg [4:0] sample_count;//for 16xoversampling ticks
  reg [2:0] bit_count;
  reg [7:0] data_reg;

  // --- NEW: CRC Verification Signals ---
  reg byte_done;
  reg expecting_crc;     // 0 = waiting for Data byte, 1 = waiting for CRC byte
  reg [7:0] running_crc;
  wire [7:0] next_crc;

  crc8_engine crc_chk (
      .crc_in  (running_crc),
      .data_in (data_reg),
      .crc_out (next_crc)
  );
  // -------------------------------------

  always @(posedge clk or posedge rst) begin

    if (rst) begin
      state         <= IDLE;
      sample_count  <= 5'd0;
      bit_count     <= 3'd0;
      data_reg      <= 8'd0;
      rx_data       <= 8'd0;
      data_valid    <= 1'b0;
      frame_error   <= 1'b0;
      crc_error     <= 1'b0;
      byte_done     <= 1'b0;
      expecting_crc <= 1'b0;
      running_crc   <= 8'h00;
    end
    else begin // --- FIXED: Added missing else begin ---

      // Default: one-clock pulses
      data_valid <= 1'b0;
      crc_error  <= 1'b0;
      byte_done  <= 1'b0;

      case (state)

        // ---------------- IDLE ----------------
        IDLE: begin
          sample_count <= 5'd0;
          bit_count    <= 3'd0;

          if (rx == 1'b0) begin
            state        <= START_CHECK;
            sample_count <= 5'd0;
            frame_error  <= 1'b0;
          end
        end

        // ------------ START CHECK -------------
        START_CHECK: begin

          if (baud16_tick) begin

            if (sample_count == 5'd7) begin//here we checks once half a bit period bcz sometimes noise should make rx=0 thats why we use it

              sample_count <= 5'd0;

              // Confirm start bit
              if (rx == 1'b0) begin//after checking if it is still 0 then it goes to data state otherwise it will go to idle state
                state     <= DATA;
                bit_count <= 3'd0;
              end

              else begin
                state <= IDLE;
              end

            end

            else begin
              sample_count <= sample_count + 1'b1;
            end

          end
        end

        // ---------------- DATA ----------------
        DATA: begin

          if (baud16_tick) begin

            if (sample_count == 5'd15) begin// the one bit period is completed 

              sample_count <= 5'd0;

              // Receive LSB first
              data_reg[bit_count] <= rx;//ex:if bit_count =0 then data_reg[0],if 1 then data_reg[1],if 2 then data_reg[2] upto data_reg[7] this is called LSB first reception

              if (bit_count == 3'd7) begin
                state <= STOP; //if we receive 8 bits or D7 then it will goes to stop state
              end

              else begin
                bit_count <= bit_count + 1'b1;
              end

            end

            else begin
              sample_count <= sample_count + 1'b1;
            end

          end
        end

        // ---------------- STOP ----------------
        STOP: begin

          if (baud16_tick) begin

            if (sample_count == 5'd15) begin

              sample_count <= 5'd0;

              if (rx == 1'b1) begin
                byte_done   <= 1'b1; // Signal that a complete valid UART byte arrived
                frame_error <= 1'b0;
              end

              else begin
                frame_error   <= 1'b1;
                expecting_crc <= 1'b0; // Reset packet sync on framing error
                running_crc   <= 8'h00;
              end

              state <= IDLE;

            end

            else begin
              sample_count <= sample_count + 1'b1;
            end

          end
        end

        // -------------- DEFAULT --------------
        default: begin
          state        <= IDLE;
          sample_count <= 5'd0;
          bit_count    <= 3'd0;
        end

      endcase

      // --- NEW: Two-Byte Packet & CRC-8 Checker ---
      if (byte_done) begin
        if (!expecting_crc) begin
          // Frame 0 (Data Byte) arrived
          rx_data       <= data_reg;
          running_crc   <= next_crc;
          expecting_crc <= 1'b1;
        end
        else begin
          // Frame 1 (CRC Byte) arrived: Remainder must be 0x00
          if (next_crc == 8'h00) begin
            data_valid <= 1'b1;
            crc_error  <= 1'b0;
          end
          else begin
            data_valid <= 1'b0;
            crc_error  <= 1'b1;
          end
          running_crc   <= 8'h00;
          expecting_crc <= 1'b0;
        end
      end
      // --------------------------------------------

    end
  end


endmodule
