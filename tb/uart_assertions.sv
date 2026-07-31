// ============================================================================
// File Name    : uart_assertions.sv
// Description  : Concurrent SystemVerilog Assertions (SVA) for UART Protocol.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

module uart_assertions #(
    parameter int DBIT = 8
)(
    input logic clk,
    input logic rst_n,
    input logic rx,
    input logic tx,
    input logic wr_uart,
    input logic rd_uart,
    input logic tx_full,
    input logic rx_empty,
    input logic frame_error,
    input logic parity_error
);

`ifndef SYNTHESIS
    // Property 1: Active-low reset must clear error flags
    property p_reset_clean;
        @(posedge clk) !rst_n |-> (frame_error == 1'b0 && parity_error == 1'b0);
    endproperty

    // Property 2: Write while full must not corrupt FIFO
    property p_write_full_guard;
        @(posedge clk) disable iff (!rst_n) (wr_uart && tx_full) |=> tx_full;
    endproperty

    // Property 3: Read while empty must remain empty
    property p_read_empty_guard;
        @(posedge clk) disable iff (!rst_n) (rd_uart && rx_empty) |=> rx_empty;
    endproperty

    A_RESET_CLEAN:       assert property (p_reset_clean)       else $error("[SVA ERROR] Reset failed to clear error flags!");
    A_WRITE_FULL_GUARD:  assert property (p_write_full_guard)  else $error("[SVA ERROR] TX FIFO state violated on full write!");
    A_READ_EMPTY_GUARD:  assert property (p_read_empty_guard)  else $error("[SVA ERROR] RX FIFO state violated on empty read!");

    C_RESET_CLEAN:       cover property (p_reset_clean);
    C_WRITE_FULL_GUARD:  cover property (p_write_full_guard);
    C_READ_EMPTY_GUARD:  cover property (p_read_empty_guard);
`endif

endmodule
