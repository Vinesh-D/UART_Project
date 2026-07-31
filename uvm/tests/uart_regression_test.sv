// ============================================================================
// File Name    : uart_regression_test.sv
// Description  : UVM Full Regression Test combining random & error sequences.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_regression_test extends uart_base_test;

    `uvm_component_utils(uart_regression_test)

    function new(string name = "uart_regression_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uart_random_seq rseq;
        uart_error_seq  eseq;
        phase.raise_objection(this);

        `uvm_info("TEST", "Starting Full UART Regression Test (Random + Error Injection)...", UVM_LOW)

        rseq = uart_random_seq::type_id::create("rseq");
        assert(rseq.randomize() with { num_trans == 30; });
        rseq.start(env.agent.sqr);

        eseq = uart_error_seq::type_id::create("eseq");
        eseq.start(env.agent.sqr);

        #200ns;
        phase.drop_objection(this);
    endtask

endclass
