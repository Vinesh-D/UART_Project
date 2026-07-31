# UART Verification Plan & Strategy Document

## 1. Objectives
- **100% Functional & Code Coverage**: Verify all framing formats (8-N-1, 8-E-1, 8-O-1) and baud rates (9600 to 115200).
- **Error Injection Verification**: Validate robust detection of Framing Errors and Parity Errors.
- **FIFO Boundary Verification**: Verify 16-deep TX/RX FIFOs under full, empty, burst write, and underflow/overflow conditions.

## 2. UVM Testbench Hierarchy
- `uart_transaction`: Sequence item defining data payload, baud rate, parity, and error injection controls.
- `uart_driver`: Drives bus interface and config registers.
- `uart_monitor`: Samples serial line and processor interface, publishing TLM packets.
- `uart_scoreboard`: Maintains expected data queue, checks data ordering, and logs error flags.
- `uart_coverage`: Collects covergroups across operations, baud rates, parity modes, and error flags.
