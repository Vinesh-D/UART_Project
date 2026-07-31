// ============================================================================
// File Name    : uart_pkg.sv
// Description  : Package bundling all UVM verification classes.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

package uvm_uart_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "uart_transaction.sv"
    `include "uart_base_seq.sv"
    `include "uart_random_seq.sv"
    `include "uart_error_seq.sv"
    `include "uart_driver.sv"
    `include "uart_monitor.sv"
    `include "uart_agent.sv"
    `include "uart_scoreboard.sv"
    `include "uart_coverage.sv"
    `include "uart_env.sv"
    `include "uart_base_test.sv"
    `include "uart_random_test.sv"
    `include "uart_regression_test.sv"

endpackage
