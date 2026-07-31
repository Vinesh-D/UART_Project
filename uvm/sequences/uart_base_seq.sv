// ============================================================================
// File Name    : uart_base_seq.sv
// Description  : Base UVM sequence for UART transactions.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_base_seq extends uvm_sequence #(uart_transaction);

    `uvm_object_utils(uart_base_seq)

    function new(string name = "uart_base_seq");
        super.new(name);
    endfunction

    task body();
        uart_transaction item;
        `uvm_info("BASE_SEQ", "Executing base UART transaction sequence...", UVM_LOW)

        `uvm_create(item)
        item.op          = UART_OP_WRITE;
        item.data        = 8'hA5;
        item.parity_mode = 2'b00; // None
        item.baud_rate   = 9600;
        item.delay       = 0;
        `uvm_send(item)
    endtask

endclass
