// ============================================================================
// File Name    : uart_scoreboard.sv
// Description  : UVM Scoreboard maintaining golden queue reference model.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

class uart_scoreboard extends uvm_scoreboard;

    uvm_analysis_imp #(uart_transaction, uart_scoreboard) item_export;

    logic [7:0] expected_queue[$];
    int num_writes       = 0;
    int num_reads        = 0;
    int num_matches      = 0;
    int num_mismatches   = 0;
    int num_frame_errors = 0;
    int num_parity_errors= 0;

    `uvm_component_utils(uart_scoreboard)

    function new(string name = "uart_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        item_export = new("item_export", this);
    endfunction

    virtual function void write(uart_transaction item);
        if (item.frame_error)  num_frame_errors++;
        if (item.parity_error) num_parity_errors++;

        if (item.op == UART_OP_WRITE) begin
            num_writes++;
            expected_queue.push_back(item.data);
            `uvm_info("SCB_WRITE", $sformatf("TX Data Pushed: 0x%0h | Queue Size: %0d", item.data, expected_queue.size()), UVM_HIGH)
        end else if (item.op == UART_OP_READ) begin
            num_reads++;
            if (expected_queue.size() > 0) begin
                logic [7:0] expected;
                expected = expected_queue.pop_front();
                if (item.rdata === expected) begin
                    num_matches++;
                    `uvm_info("SCB_MATCH", $sformatf("MATCH! Expected: 0x%0h, Got: 0x%0h", expected, item.rdata), UVM_HIGH)
                end else begin
                    num_mismatches++;
                    `uvm_error("SCB_MISMATCH", $sformatf("MISMATCH! Expected: 0x%0h, Got: 0x%0h", expected, item.rdata))
                end
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCOREBOARD_SUMMARY", "==================================================", UVM_LOW)
        `uvm_info("SCOREBOARD_SUMMARY", $sformatf(" Total Writes        : %0d", num_writes), UVM_LOW)
        `uvm_info("SCOREBOARD_SUMMARY", $sformatf(" Total Reads         : %0d", num_reads), UVM_LOW)
        `uvm_info("SCOREBOARD_SUMMARY", $sformatf(" Matches             : %0d", num_matches), UVM_LOW)
        `uvm_info("SCOREBOARD_SUMMARY", $sformatf(" Mismatches          : %0d", num_mismatches), UVM_LOW)
        `uvm_info("SCOREBOARD_SUMMARY", $sformatf(" Framing Errors Seen : %0d", num_frame_errors), UVM_LOW)
        `uvm_info("SCOREBOARD_SUMMARY", $sformatf(" Parity Errors Seen  : %0d", num_parity_errors), UVM_LOW)
        `uvm_info("SCOREBOARD_SUMMARY", "==================================================", UVM_LOW)

        if (num_mismatches > 0) begin
            `uvm_error("FINAL_STATUS", "TEST FAILED: Data mismatches detected!")
        end else begin
            `uvm_info("FINAL_STATUS", "TEST PASSED: UART transactions verified successfully!", UVM_LOW)
        end
    endfunction

endclass
