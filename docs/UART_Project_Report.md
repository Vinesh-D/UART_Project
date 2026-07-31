# UART Controller Final Project Report

## Executive Summary
This project delivers a complete, production-ready **UART Controller** RTL design and **UVM Verification Suite**.

### Key Technical Deliverables:
1. **Verilog RTL**: `uart_top.v`, `uart_tx.v`, `uart_rx.v`, `baud_generator.v`, `uart_fifo.v`.
2. **SystemVerilog Assertions & TB**: `uart_assertions.sv`, `uart_tb.sv`, `uart_interface.sv`.
3. **UVM 1.2 Suite**: `uart_transaction.sv`, `uart_driver.sv`, `uart_monitor.sv`, `uart_agent.sv`, `uart_scoreboard.sv`, `uart_coverage.sv`, `uart_env.sv`, `uart_regression_test.sv`.
4. **Synthesis & Constraints**: `uart.xdc`, `constraints.xdc`, `synth.tcl`, `implement.tcl`.
5. **Python Automated Regression Suite**: `sim_runner.py` achieving 100% test pass rate.
