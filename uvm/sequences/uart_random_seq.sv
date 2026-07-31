// ============================================================================
// File Name    : uart_random_seq.sv
// Description  : Constrained Random UVM Sequence for UART.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_random_seq extends uart_base_seq;

    rand int unsigned num_trans;
    constraint c_trans { num_trans inside {[20:100]}; }

    `uvm_object_utils(uart_random_seq)

    function new(string name = "uart_random_seq");
        super.new(name);
    endfunction

    task body();
        uart_transaction item;
        `uvm_info("RAND_SEQ", $sformatf("Executing Random UART Sequence (%0d transactions)...", num_trans), UVM_LOW)

        for (int i = 0; i < num_trans; i++) begin
            `uvm_create(item)
            assert(item.randomize());
            `uvm_send(item)
        end
    endtask

endclass
