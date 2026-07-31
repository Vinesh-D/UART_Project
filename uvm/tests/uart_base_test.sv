// ============================================================================
// File Name    : uart_base_test.sv
// Description  : UVM Base Test class.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_base_test extends uvm_test;

    uart_env env;

    `uvm_component_utils(uart_base_test)

    function new(string name = "uart_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = uart_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);
        uart_base_seq seq;
        phase.raise_objection(this);
        `uvm_info("TEST", "Starting Base UART Test...", UVM_LOW)
        seq = uart_base_seq::type_id::create("seq");
        seq.start(env.agent.sqr);
        #100ns;
        phase.drop_objection(this);
    endtask

endclass
