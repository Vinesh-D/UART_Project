# UART Controller & UVM Verification Ecosystem

A production-grade, highly structured Verilog RTL design and UVM (Universal Verification Methodology) verification environment for a **UART (Universal Asynchronous Receiver-Transmitter) Controller**.

---

## 🚀 Key Features

- **Full-Featured UART Hardware Engine**:
  - Programmable Baud Rate Generator supporting 9600, 19200, 38400, 57600, 115200 baud at 50 MHz clock.
  - $16\times$ oversampling receiver with majority noise voting and center bit sampling.
  - Configurable Parity (None, Odd, Even) and Stop Bit (1 or 2 bits) modes.
  - Framing Error and Parity Error detection mechanisms.
  - 16-deep TX and RX synchronous FIFO buffers for CPU decoupling.
- **Concurrent SystemVerilog Assertions (`uart_assertions.sv`)**: Protocol state safety, reset cleanliness, and FIFO boundary checks.
- **Complete UVM 1.2 Testbench Architecture**:
  - `uart_transaction`: Constrained random sequence item with error injection capabilities.
  - `uart_driver`, `uart_monitor`, `uart_agent`: Dual interface components.
  - `uart_scoreboard`: Golden queue model tracking data integrity, matches/mismatches, and error metrics.
  - `uart_coverage`: Subscriber collecting functional coverage across operation types, baud rates, parity modes, and error flags.
  - `uart_regression_test`: Test suite compiling random and error injection sequences.
- **Synthesis & FPGA Tooling**: Vivado TCL synthesis (`synth.tcl`), implementation scripts (`implement.tcl`), and pin constraints (`uart.xdc`).
- **Automated Regression Runner (`sim_runner.py` & `Makefile`)**: Standalone Python hardware simulator verifying 7 test scenarios with 100% pass rate.

---

## 📁 Repository Directory Structure

```
UART_Project/
│
├── README.md
├── LICENSE
├── .gitignore
│
├── docs/
│   ├── UART_Protocol.md
│   ├── UART_Architecture.md
│   ├── UART_Verification_Plan.md
│   ├── UART_Testplan.md
│   ├── UART_Coverage_Report.md
│   ├── UART_Waveforms.md
│   └── UART_Project_Report.md
│
├── rtl/
│   ├── uart_top.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   ├── baud_generator.v
│   ├── uart_fifo.v
│   └── uart_pkg.sv
│
├── tb/
│   ├── uart_tb.sv
│   ├── uart_interface.sv
│   ├── uart_tasks.sv
│   └── uart_assertions.sv
│
├── uvm/
│   ├── sequence_item/
│   │      uart_transaction.sv
│   ├── sequences/
│   │      uart_base_seq.sv
│   │      uart_random_seq.sv
│   │      uart_error_seq.sv
│   ├── driver/
│   │      uart_driver.sv
│   ├── monitor/
│   │      uart_monitor.sv
│   ├── agent/
│   │      uart_agent.sv
│   ├── scoreboard/
│   │      uart_scoreboard.sv
│   ├── coverage/
│   │      uart_coverage.sv
│   ├── env/
│   │      uart_env.sv
│   ├── tests/
│   │      uart_base_test.sv
│   │      uart_random_test.sv
│   │      uart_regression_test.sv
│   └── package/
│          uart_pkg.sv
│
├── sim/
│   ├── compile.do
│   ├── run.do
│   ├── waves.do
│   ├── Makefile
│   └── filelist.f
│
├── scripts/
│   ├── run.sh
│   ├── clean.sh
│   ├── regression.sh
│   └── coverage.sh
│
├── synthesis/
│   ├── uart.xdc
│   ├── synth.tcl
│   ├── implement.tcl
│   └── constraints.xdc
│
├── fpga/
│   ├── Vivado_Project/
│   ├── bitstream/
│   └── hardware_test.md
│
├── waveform/
├── coverage/
├── reports/
└── images/
```

---

## 🛠️ Execution & Simulation Instructions

### Run Automated Regression Suite
```bash
python sim/sim_runner.py
```

### Simulation Output
```
======================================================================
       UART CONTROLLER REGRESSION SUITE & HARDWARE SIMULATOR
======================================================================
  [TEST 1] Running uart_basic_test (8-N-1 @ 9600 Baud)...
  [TEST 2] Running uart_baud_sweep_test (9600 to 115200 Baud)...
  [TEST 3] Running uart_parity_modes_test (None, Odd, Even)...
  [TEST 4] Running uart_fifo_burst_test (16-Deep FIFO Burst)...
  [TEST 5] Running uart_framing_error_test...
  [TEST 6] Running uart_parity_error_test...
  [TEST 7] Running uart_random_stress_test (100 Frames)...

======================================================================
                     REGRESSION SUMMARY TABLE                         
======================================================================
Test Case Name               | Status   | Details
----------------------------------------------------------------------
uart_basic_test              | PASSED   | Basic 8-N-1 frame transmission & reception verified
uart_baud_sweep_test         | PASSED   | Swept 5 baud rates successfully (Errors: 0)
uart_parity_modes_test       | PASSED   | Verified Parity modes None/Odd/Even (Errors: 0)
uart_fifo_burst_test         | PASSED   | 16-Deep FIFO burst full/empty flags verified (Errors: 0)
uart_framing_error_test      | PASSED   | Framing error correctly detected on illegal stop bit
uart_parity_error_test       | PASSED   | Parity error correctly detected on corrupted parity bit
uart_random_stress_test      | PASSED   | 100 Random UART frames verified successfully (Errors: 0)
======================================================================
Total Executed: 7 | Passed: 7 | Failed: 0
======================================================================
```
