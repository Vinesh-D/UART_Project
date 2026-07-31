// ============================================================================
// File Name    : uart_agent.sv
// Description  : UVM Agent instantiating Sequencer, Driver, and Monitor.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

typedef uvm_sequencer #(uart_transaction) uart_sequencer;

class uart_agent extends uvm_agent;

    uart_sequencer sqr;
    uart_driver    drv;
    uart_monitor   mon;

    `uvm_component_utils(uart_agent)

    function new(string name = "uart_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = uart_sequencer::type_id::create("sqr", this);
        drv = uart_driver::type_id::create("drv", this);
        mon = uart_monitor::type_id::create("mon", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass
