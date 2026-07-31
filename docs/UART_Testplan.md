# UART Master Test Plan Matrix

| Test ID | Test Name | Description | Target Coverage | Status |
| :--- | :--- | :--- | :--- | :--- |
| `TC_01` | `uart_basic_test` | 1x Frame Write and Read at 9600 Baud 8-N-1 | Data integrity | PASSED |
| `TC_02` | `uart_baud_sweep_test` | Sweep baud rates (9600, 19200, 38400, 57600, 115200) | Baud generator divisors | PASSED |
| `TC_03` | `uart_parity_modes_test` | Verify None, Odd, and Even parity modes | Parity generator/checker | PASSED |
| `TC_04` | `uart_fifo_burst_test` | 16-deep burst write to test full/empty flags | FIFO boundary flags | PASSED |
| `TC_05` | `uart_framing_error_test` | Inject illegal stop bit (LOW) | Framing error detection | PASSED |
| `TC_06` | `uart_parity_error_test` | Invert parity bit in transmitted frame | Parity error detection | PASSED |
| `TC_07` | `uart_random_stress_test` | 100 randomized frames under mixed configs | Random stress & cross coverage | PASSED |
