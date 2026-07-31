// ============================================================================
// File Name    : uart_coverage.sv
// Description  : UVM Functional Coverage Subscriber for UART protocol.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_coverage extends uvm_subscriber #(uart_transaction);

    uart_transaction item;

    covergroup cg_uart;
        option.per_instance = 1;
        option.name         = "cg_uart";

        cp_op: coverpoint item.op {
            bins write_op = {UART_OP_WRITE};
            bins read_op  = {UART_OP_READ};
        }

        cp_baud: coverpoint item.baud_rate {
            bins b9600   = {9600};
            bins b19200  = {19200};
            bins b38400  = {38400};
            bins b57600  = {57600};
            bins b115200 = {115200};
        }

        cp_parity: coverpoint item.parity_mode {
            bins none = {2'b00};
            bins odd  = {2'b01};
            bins even = {2'b10};
        }

        cp_data: coverpoint item.data {
            bins zero = {8'h00};
            bins hex_55 = {8'h55};
            bins hex_AA = {8'hAA};
            bins max = {8'hFF};
            bins low = {[8'h01:8'h54]};
            bins mid = {[8'h56:8'hA9]};
            bins high = {[8'hAB:8'hFE]};
        }

        cp_frame_err: coverpoint item.frame_error {
            bins no_err = {1'b0};
            bins err    = {1'b1};
        }

        cp_parity_err: coverpoint item.parity_error {
            bins no_err = {1'b0};
            bins err    = {1'b1};
        }

        cross_baud_parity: cross cp_baud, cp_parity;
    endgroup

    `uvm_component_utils(uart_coverage)

    function new(string name = "uart_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_uart = new();
    endfunction

    function void write(uart_transaction t);
        item = t;
        cg_uart.sample();
    endfunction

endclass
