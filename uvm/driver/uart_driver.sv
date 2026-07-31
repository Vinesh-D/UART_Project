// ============================================================================
// File Name    : uart_driver.sv
// Description  : UVM Driver for UART Controller Interface.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_driver extends uvm_driver #(uart_transaction);

    virtual uart_interface #(8, 11) vif;

    `uvm_component_utils(uart_driver)

    function new(string name = "uart_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual uart_interface #(8, 11))::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", "Virtual interface not found in uart_driver!")
        end
    endfunction

    task run_phase(uvm_phase phase);
        vif.drv_cb.wr_uart     <= 1'b0;
        vif.drv_cb.rd_uart     <= 1'b0;
        vif.drv_cb.wdata       <= 8'h00;
        vif.drv_cb.dvsr        <= 11'd325; // 9600 Baud @ 50MHz
        vif.drv_cb.parity_mode <= 2'b00;
        vif.drv_cb.stop_bits   <= 1'b0;

        forever begin
            seq_item_port.get_next_item(req);
            drive_transaction(req);
            seq_item_port.item_done();
        end
    endtask

    task drive_transaction(uart_transaction item);
        repeat (item.delay) @(vif.drv_cb);

        vif.drv_cb.parity_mode <= item.parity_mode;
        vif.drv_cb.stop_bits   <= item.stop_bits;
        
        // Convert baud rate to divisor
        if (item.baud_rate == 115200)      vif.drv_cb.dvsr <= 11'd27;
        else if (item.baud_rate == 57600)  vif.drv_cb.dvsr <= 11'd54;
        else                               vif.drv_cb.dvsr <= 11'd325; // Default 9600

        if (item.op == UART_OP_WRITE) begin
            vif.drv_cb.wr_uart <= 1'b1;
            vif.drv_cb.wdata   <= item.data;
            @(vif.drv_cb);
            vif.drv_cb.wr_uart <= 1'b0;
        end else if (item.op == UART_OP_READ) begin
            vif.drv_cb.rd_uart <= 1'b1;
            @(vif.drv_cb);
            vif.drv_cb.rd_uart <= 1'b0;
        end else begin
            @(vif.drv_cb);
        end
    endtask

endclass
