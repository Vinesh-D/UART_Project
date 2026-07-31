# FPGA Hardware Testing Procedure Guide

## Target Hardware
- **Board**: Xilinx Basys 3 / Digilent Artix-7 XC7A35T
- **System Clock**: 50 MHz
- **USB-UART Bridge**: FT2232HQ

## Hardware Testing Steps
1. Connect Basys 3 board via USB cable to PC.
2. Open Vivado Hardware Manager and program bitstream: `fpga/bitstream/uart_top.bit`.
3. Open a terminal emulator (e.g. TeraTerm, PuTTY, or Serial Monitor) at `9600 Baud, 8 Data Bits, No Parity, 1 Stop Bit`.
4. Type characters into the terminal; observe loopback echo and LED status indicators (`tx_full`, `rx_empty`, `frame_error`).
