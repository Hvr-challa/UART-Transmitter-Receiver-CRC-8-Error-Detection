`timescale 1ns / 1ps

module uart_top_tb;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire [7:0] rx_data;
    wire data_valid;
    wire frame_error;
    wire crc_error;      // --- NEW ---
    wire tx_busy;

    reg error_injection;

    // DUT
    uart_top dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .rx_data(rx_data),
        .data_valid(data_valid),
        .frame_error(frame_error),
        .crc_error(crc_error),   // --- NEW ---
        .tx_busy(tx_busy)
    );

    // 50 MHz clock
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    // Display frame error detection point
    always @(posedge frame_error) begin
        $display("--------------------------------------");
        $display("FRAME ERROR DETECTED!");
        $display("Time         = %0t", $time);
        $display("TX DATA      = %h", tx_data);
        $display("RX DATA      = %h", rx_data);
        $display("--------------------------------------");
    end

    // --- NEW: Display CRC error detection point ---
    always @(posedge crc_error) begin
        $display("--------------------------------------");
        $display("CRC ERROR DETECTED (BIT FLIP CAUGHT)!");
        $display("Time         = %0t", $time);
        $display("TX DATA      = %h", tx_data);
        $display("CORRUPTED RX = %h", rx_data);
        $display("--------------------------------------");
    end

    // Monitor successful reception
    always @(posedge data_valid) begin
        $display("--------------------------------------");
        $display("UART DATA RECEIVED & CRC VERIFIED!");
        $display("Time         = %0t", $time);
        $display("TX DATA      = %h", tx_data);
        $display("RX DATA      = %h", rx_data);
        $display("CRC ERROR    = %b", crc_error);
        $display("DATA VALID   = %b", data_valid);
        $display("--------------------------------------");
    end

    // Normal transmission task (Data + CRC frame)
    task transmit_normal;
        input [7:0] data;
        begin
            @(negedge clk);
            tx_data = data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            wait(tx_busy == 1'b1);
            wait(data_valid == 1'b1);
            #20;

            if (rx_data == data && frame_error == 1'b0 && crc_error == 1'b0)
                $display("PASS: NORMAL BYTE %h (CRC PASSED)", data);
            else
                $display("FAIL: NORMAL BYTE %h", data);

            wait(tx_busy == 1'b0);
        end
    endtask

    // Transmission task with corrupted stop bit
    task transmit_with_error;
        input [7:0] data;
        begin
            @(negedge clk);
            tx_data = data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            wait(tx_busy == 1'b1);

            begin : INJECT_STOP_ERROR
                forever begin
                    @(negedge clk);
                    if (dut.rx_unit.state == 2'b11 &&
                        dut.rx_unit.sample_count == 5'd15 &&
                        dut.baud16_tick == 1'b1) begin

                        error_injection = 1'b1;
                        force dut.rx_delayed = 1'b0;
                        @(posedge clk);
                        #1;
                        release dut.rx_delayed;
                        disable INJECT_STOP_ERROR;
                    end
                end
            end

            wait(frame_error == 1'b1);
            wait(tx_busy == 1'b0);
            #40;
            $display("PASS: BYTE %h - FRAME ERROR DETECTED", data);
            error_injection = 1'b0;
        end
    endtask

    // --- NEW: Transmission task with Data Bit-Flip (CRC Error Test) ---
    task transmit_with_crc_error;
        input [7:0] data;
        begin
            @(negedge clk);
            tx_data = data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            wait(tx_busy == 1'b1);

            // Corrupt Bit 2 of the Data Frame right when RX samples it
            begin : INJECT_BIT_FLIP
                forever begin
                    @(negedge clk);
                    if (dut.rx_unit.state == 2'b10 &&
                        dut.rx_unit.bit_count == 3'd2 &&
                        dut.rx_unit.sample_count == 5'd15 &&
                        dut.baud16_tick == 1'b1) begin

                        error_injection = 1'b1;
                        force dut.rx_delayed = ~dut.tx; // Invert the bit!
                        @(posedge clk);
                        #1;
                        release dut.rx_delayed;
                        disable INJECT_BIT_FLIP;
                    end
                end
            end

            wait(crc_error == 1'b1);
            wait(tx_busy == 1'b0);
            #40;
            $display("PASS: BYTE %h - BIT FLIP DETECTED BY CRC-8", data);
            error_injection = 1'b0;
        end
    endtask

    // Main test sequence
    initial begin
        rst = 1'b1;
        tx_start = 1'b0;
        tx_data = 8'h00;
        error_injection = 1'b0;

        #200;
        rst = 1'b0;

        $display("\n========== TRANSMISSION 1 (NORMAL + CRC) ==========");
        transmit_normal(8'hA5);

        $display("\n========== TRANSMISSION 2 (NORMAL + CRC) ==========");
        transmit_normal(8'h3C);

        $display("\n========== TRANSMISSION 3 (STOP BIT FRAME ERROR) ==========");
        transmit_with_error(8'h5A);

        $display("\n========== TRANSMISSION 4 (DATA BIT-FLIP CRC ERROR) ==========");
        transmit_with_crc_error(8'hC3);

        $display("\n====================================");
        $display("ALL FOUR TRANSMISSIONS COMPLETED");
        $display("====================================");

        #1000;
        $finish;
    end

    // Simulation timeout (extended slightly to fit 2-byte CRC frames)
    initial begin
        #20000000;
        $display("SIMULATION TIMEOUT");
        $finish;
    end

endmodule