// ============================================================================
// File Name    : uart_env.sv
// Description  : UVM Environment container for UART verification.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_env extends uvm_env;

    uart_agent      agent;
    uart_scoreboard scoreboard;
    uart_coverage   coverage;

    `uvm_component_utils(uart_env)

    function new(string name = "uart_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = uart_agent::type_id::create("agent", this);
        scoreboard = uart_scoreboard::type_id::create("scoreboard", this);
        coverage   = uart_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.mon.ap.connect(scoreboard.item_export);
        agent.mon.ap.connect(coverage.analysis_export);
    endfunction

endclass
