// ============================================================================
// File Name    : uart_monitor.sv
// Description  : UVM Monitor sampling signals and broadcasting via TLM ports.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_monitor extends uvm_monitor;

    virtual uart_interface #(8, 11) vif;
    uvm_analysis_port #(uart_transaction) ap;

    `uvm_component_utils(uart_monitor)

    function new(string name = "uart_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual uart_interface #(8, 11))::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", "Virtual interface not found in uart_monitor!")
        end
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            uart_transaction item;
            @(vif.mon_cb);
            if (vif.mon_cb.wr_uart || vif.mon_cb.rd_uart || vif.mon_cb.frame_error || vif.mon_cb.parity_error) begin
                item              = uart_transaction::type_id::create("item");
                item.op           = vif.mon_cb.wr_uart ? UART_OP_WRITE : (vif.mon_cb.rd_uart ? UART_OP_READ : UART_OP_IDLE);
                item.data         = vif.mon_cb.wdata;
                item.rdata        = vif.mon_cb.rdata;
                item.tx_full      = vif.mon_cb.tx_full;
                item.rx_empty     = vif.mon_cb.rx_empty;
                item.frame_error  = vif.mon_cb.frame_error;
                item.parity_error = vif.mon_cb.parity_error;
                ap.write(item);
            end
        end
    endtask

endclass
