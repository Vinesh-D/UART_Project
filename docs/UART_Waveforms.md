# UART Waveform Analysis Guide

## 1. Serial Transmission (`tx_wave.png`)
- **Start Bit**: `tx` transitions from HIGH to LOW for 16 `s_tick` periods.
- **Data Bits**: `tx` shifts 8 data bits LSB first.
- **Stop Bit**: `tx` returns to HIGH for 16 `s_tick` periods. `tx_done_tick` asserts on completion.

## 2. Serial Reception (`rx_wave.png`)
- **Center Sampling**: `uart_rx` samples at tick 7 of each 16-tick oversampling period to ensure robust noise immunity.
- **Error Assertion**: `frame_error` asserts if stop bit is sampled LOW. `parity_error` asserts if parity check fails.
