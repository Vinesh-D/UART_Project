// ============================================================================
// File Name    : uart_transaction.sv
// Description  : UVM Sequence Item for UART Transactions (Data, Parity, Errors).
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

typedef enum bit [1:0] {
    UART_OP_WRITE = 2'b01,
    UART_OP_READ  = 2'b10,
    UART_OP_IDLE  = 2'b00
} uart_op_e;

class uart_transaction extends uvm_sequence_item;

    rand uart_op_e     op;
    rand logic [7:0]   data;
    rand logic [1:0]   parity_mode;
    rand logic         stop_bits;
    rand int unsigned  baud_rate;
    rand logic         inject_frame_error;
    rand logic         inject_parity_error;
    rand int unsigned  delay;

    logic [7:0]        rdata;
    logic              tx_full;
    logic              rx_empty;
    logic              frame_error;
    logic              parity_error;

    constraint c_baud   { baud_rate inside {9600, 19200, 38400, 57600, 115200}; }
    constraint c_delay  { delay inside {[0:10]}; }
    constraint c_errors { soft inject_frame_error == 1'b0; soft inject_parity_error == 1'b0; }

    `uvm_object_utils_begin(uart_transaction)
        `uvm_field_enum(uart_op_e, op, UVM_ALL_ON)
        `uvm_field_int(data,                UVM_ALL_ON)
        `uvm_field_int(rdata,               UVM_ALL_ON)
        `uvm_field_int(parity_mode,         UVM_ALL_ON)
        `uvm_field_int(stop_bits,           UVM_ALL_ON)
        `uvm_field_int(baud_rate,           UVM_ALL_ON)
        `uvm_field_int(inject_frame_error,  UVM_ALL_ON)
        `uvm_field_int(inject_parity_error, UVM_ALL_ON)
        `uvm_field_int(frame_error,         UVM_ALL_ON)
        `uvm_field_int(parity_error,        UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "uart_transaction");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("op=%s | data=0x%0h | rdata=0x%0h | parity_mode=%0d | frame_err=%0b | parity_err=%0b",
                         op.name(), data, rdata, parity_mode, frame_error, parity_error);
    endfunction

endclass
