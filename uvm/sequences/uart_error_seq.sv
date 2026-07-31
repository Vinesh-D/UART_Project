// ============================================================================
// File Name    : uart_error_seq.sv
// Description  : Error Injection UVM Sequence (Framing & Parity errors).
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_error_seq extends uart_base_seq;

    `uvm_object_utils(uart_error_seq)

    function new(string name = "uart_error_seq");
        super.new(name);
    endfunction

    task body();
        uart_transaction item;
        `uvm_info("ERR_SEQ", "Executing Error Injection Sequence (Framing & Parity Errors)...", UVM_LOW)

        // 1. Inject Framing Error
        `uvm_create(item)
        item.op                  = UART_OP_WRITE;
        item.data                = 8'h3C;
        item.inject_frame_error  = 1'b1;
        item.inject_parity_error = 1'b0;
        `uvm_send(item)

        // 2. Inject Parity Error
        `uvm_create(item)
        item.op                  = UART_OP_WRITE;
        item.data                = 8'hC3;
        item.parity_mode         = 2'b01; // Odd
        item.inject_frame_error  = 1'b0;
        item.inject_parity_error = 1'b1;
        `uvm_send(item)
    endtask

endclass
