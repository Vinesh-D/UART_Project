# UART Controller Micro-Architecture Document

## 1. Top-Level Micro-Architecture

```
                                  UART CONTROLLER (uart_top)
            +------------------------------------------------------------------+
            |                                                                  |
            |   +-----------------+                                            |
clk ------->|   Baud Generator    |                                            |
rst_n ----->| (baud_generator)  |------ tick (16x oversampling)              |
dvsr ------>|                     |        |                                   |
            +-----------------+        |                                   |
                                       |                                   |
            +-----------------+        v       +-----------------+         |
wdata ----->|     TX FIFO     |---> din ------>| UART TX (FSM)   |--------> tx
wr_uart --->|   (uart_fifo)   |   tx_start---->|    (uart_tx)    |         |
tx_full <---|                 |<--tx_done_tick-|                 |         |
            +-----------------+                +-----------------+         |
                                                                           |
            +-----------------+                +-----------------+         |
rdata <-----|     RX FIFO     |<-- dout -------| UART RX (FSM)   |<-------- rx
rd_uart --->|   (uart_fifo)   |<--rx_done_tick-|    (uart_rx)    |         |
rx_empty <--|                 |                |                 |-- frame_error
            +-----------------+                +-----------------+-- parity_error
                                                                           |
            +------------------------------------------------------------------+
```

## 2. Module Responsibilities
- **`baud_generator.v`**: Divides system clock down to $16\times$ baud oversampling ticks.
- **`uart_tx.v`**: FSM shifting out Start bit, 8 Data bits, optional Parity bit, and Stop bit.
- **`uart_rx.v`**: $16\times$ oversampling receiver FSM with majority voting, framing error, and parity error detection.
- **`uart_fifo.v`**: 16-deep synchronous FIFO buffers for decouling CPU operations from baud rate timing.
