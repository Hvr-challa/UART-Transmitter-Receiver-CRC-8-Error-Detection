`timescale 1ns / 1ps

module uart_transmitter(
  input wire clk,
  input wire reset,
  input wire baud16_tick,
  input wire[7:0]tx_data,
  input wire tx_start,
  output reg tx,
  output reg tx_busy
);
  localparam IDLE=2'b00;
  localparam START=2'b01;
  localparam DATA=2'b10;
  localparam STOP=2'b11;
  
  reg[1:0]state;
  reg[7:0]data_reg;
  reg[2:0]bit_count;
  reg[4:0]sample_count;

  // --- NEW: CRC-8 Signals ---
  reg sending_crc;         // 0 = Sending Data byte, 1 = Sending CRC byte
  reg [7:0] latched_data;
  wire [7:0] computed_crc;

  crc8_engine crc_calc (
      .crc_in  (8'h00),
      .data_in (latched_data),
      .crc_out (computed_crc)
  );
  // --------------------------
  
  always @(posedge clk or posedge reset)begin
    if(reset)begin
      state<=IDLE;
      tx<=1'b1;
      tx_busy<=1'b0;
      data_reg<=8'b0;
      sample_count<=5'b0;
      bit_count<=3'b0;
      sending_crc<=1'b0;
      latched_data<=8'b0;
    end
    else begin
      case(state)
        IDLE:begin
          tx<=1'b1;
          sample_count<=5'b0;
          if(sending_crc)begin
            // Automatically load and send CRC byte right after Data byte
            data_reg<=computed_crc;
            tx_busy<=1'b1;
            state<=START;
          end
          else if(tx_start)begin
            latched_data<=tx_data;
            data_reg<=tx_data;
            tx_busy<=1'b1;
            state<=START;
          end
          else begin
            tx_busy<=1'b0;
          end
        end
        
        START:begin
          tx<=1'b0;
          tx_busy<=1'b1;
          if(baud16_tick)begin
            if(sample_count==5'd15)begin
              sample_count<=5'd0;
              bit_count<=3'd0;
              state<=DATA;
            end
            else begin
              sample_count<=sample_count+1'b1;
            end
          end
        end
        
        DATA:begin
          tx<=data_reg[bit_count];
          tx_busy<=1'b1;
          if(baud16_tick)begin
            if(sample_count==5'd15)begin
              sample_count<=5'd0;
              if(bit_count==3'd7)begin
                bit_count<=3'd0;
                state<=STOP;
              end
              else begin
                bit_count<=bit_count+1'b1;
              end
            end
            else begin
              sample_count<=sample_count+1'b1;
            end
          end
        end
        
        STOP:begin
          tx<=1'b1;
          tx_busy<=1'b1;
          if(baud16_tick)begin
            if(sample_count==5'd15)begin
              sample_count<=5'd0;
              state<=IDLE;
              // Toggle between Data frame (0) and CRC frame (1)
              sending_crc<=~sending_crc;
            end
            else begin
              sample_count<=sample_count+1'b1;
            end
          end
        end
        
        default:begin
          state<=IDLE;
          tx<=1'b1;
          tx_busy<=1'b0;
          sample_count<=5'd0;
          bit_count<=3'd0;
          sending_crc<=1'b0;
        end
      endcase
    end
  end
endmodule