# Design and Simulation of an 8-bit UART Transmitter and Receiver with 16× Oversampling and CRC-8 Error Detection

## 1. Project Overview

This project implements an 8-bit UART (Universal Asynchronous Receiver Transmitter) communication system using Verilog HDL.

The design uses 16× oversampling at the receiver for reliable data sampling and CRC-8 error detection to identify corrupted data during transmission.

The transmitter sends an 8-bit data frame followed by its calculated CRC-8 byte. The receiver verifies the received data using CRC and identifies transmission errors.

The complete design is developed and functionally verified using Xilinx Vivado.

## 2. Project Objectives

- Design an 8-bit UART transmitter and receiver.
- Implement 16× oversampling for receiver operation.
- Generate baud-rate timing using a baud-rate generator.
- Implement CRC-8 error detection.
- Detect framing errors caused by invalid stop bits.
- Verify normal and corrupted data transmissions through simulation.

## 3. System Architecture
![UART CRC-8 Architecture](Documentation/uart_crc8_architecture.png)
The project consists of the following major blocks:

1. Baud Rate Generator
2. UART Transmitter
3. UART Receiver
4. CRC-8 Generator
5. Error Detection Logic

### Communication Flow

- The transmitter accepts 8-bit parallel data.
- UART serializes and transmits the data.
- The CRC-8 module generates an error-checking byte.
- The transmitter sends the CRC byte after the data byte.
- The receiver reconstructs the data.
- The receiver checks the CRC and identifies transmission errors.

## 4. Design Specifications

| Parameter | Specification |
|---|---|
| Communication | UART |
| Data Width | 8 bits |
| Baud Rate Setting | 9600 bps |
| Oversampling | 16× |
| CRC Width | 8 bits |
| CRC Polynomial | 0x07 |
| Initial CRC Value | 0x00 |
| HDL | Verilog |
| Design Tool | Xilinx Vivado 2024.2 |

## 5. RTL Modules

| Module | Description |
|---|---|
| `uart_top.v` | Top-level module connecting all blocks |
| `uart_tx.v` | UART transmitter |
| `uart_rx_16x.v` | UART receiver with 16× oversampling |
| `baud_generator_16x.v` | Generates 16× baud-rate timing pulses |
| `crc.v` | CRC-8 calculation logic |
| `uart_tb.v` | Testbench for functional verification |

## 6. CRC-8 Error Detection

The project uses CRC-8 with:

- Polynomial: 0x07
- Initial value: 0x00

CRC is calculated from the transmitted data byte. The receiver uses the received data and CRC byte to verify the transmission.

A successful CRC check indicates that no error was detected by the CRC mechanism. A failed check indicates possible data corruption.

## 7. Simulation and Verification

Four test scenarios were implemented.

| Test | Input Data | Test Condition | Expected Result |
|---|---|---|---|
| 1 | A5 | Normal transmission | CRC passed |
| 2 | 3C | Normal transmission | CRC passed |
| 3 | 5A | Invalid stop bit | Frame error detected |
| 4 | C3 | Data-bit corruption | CRC error detected |

### Simulation Results

- Transmission 1: PASS
- Transmission 2: PASS
- Transmission 3: PASS — Frame error detected
- Transmission 4: PASS — CRC error detected

All four test scenarios passed in Vivado behavioral simulation.
### Detailed Simulation Results

For the complete test results, see:

[Simulation Results](Documentation/simulation_results.txt)
## 8. Simulation Waveform

The following waveform shows the UART communication and error detection scenarios.

![UART Simulation Waveform](Simulation_Results/waveform_overview.png)

## 9. Tools and Technologies

- Verilog HDL
- Xilinx Vivado 2024.2
- Vivado Simulator (XSim)
- Ubuntu Linux

## 10. Future Enhancements

- Configurable baud-rate selection.
- Parity-bit support.
- FIFO-based UART buffering.
- FPGA hardware implementation and testing.
- Additional error-detection test cases.

## 11. Conclusion

This project demonstrates the design and functional verification of an 8-bit UART transmitter and receiver using Verilog HDL.

The implementation combines 16× oversampling, CRC-8 error detection, and framing-error detection to improve communication reliability. The four simulation scenarios successfully demonstrate normal data reception and error detection.
