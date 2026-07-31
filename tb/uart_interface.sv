// ============================================================================
// File Name    : uart_interface.sv
// Description  : SystemVerilog Virtual Interface for UART controller.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

interface uart_interface #(
    parameter int DBIT = 8,
    parameter int DVSR_W = 11
)(
    input logic clk
);

    logic               rst_n;
    logic               rx;
    logic               tx;
    logic               rd_uart;
    logic               wr_uart;
    logic [DBIT-1:0]    wdata;
    logic [DBIT-1:0]    rdata;
    logic [DVSR_W-1:0]  dvsr;
    logic [1:0]         parity_mode;
    logic               stop_bits;
    logic               tx_full;
    logic               rx_empty;
    logic               tx_empty;
    logic               rx_full;
    logic               frame_error;
    logic               parity_error;

    // Clocking block for driver
    clocking drv_cb @(posedge clk);
        default input #1ns output #1ns;
        output rd_uart, wr_uart, wdata, dvsr, parity_mode, stop_bits, rx, rst_n;
        input  rdata, tx_full, rx_empty, tx_empty, rx_full, frame_error, parity_error, tx;
    endclocking

    // Clocking block for monitor
    clocking mon_cb @(posedge clk);
        default input #1ns output #1ns;
        input rd_uart, wr_uart, wdata, rdata, dvsr, parity_mode, stop_bits,
              tx_full, rx_empty, tx_empty, rx_full, frame_error, parity_error, rx, tx, rst_n;
    endclocking

    modport drv_mp (clocking drv_cb, output rst_n);
    modport mon_mp (clocking mon_cb);

endinterface
