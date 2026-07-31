// ============================================================================
// File Name    : uart_random_test.sv
// Description  : UVM Constrained Random Test.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_random_test extends uart_base_test;

    `uvm_component_utils(uart_random_test)

    function new(string name = "uart_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        uart_random_seq seq;
        phase.raise_objection(this);
        `uvm_info("TEST", "Starting Constrained Random UART Test...", UVM_LOW)
        seq = uart_random_seq::type_id::create("seq");
        assert(seq.randomize() with { num_trans == 50; });
        seq.start(env.agent.sqr);
        #200ns;
        phase.drop_objection(this);
    endtask

endclass
