// ============================================================================
// File Name    : uart_top.v
// Description  : Top-level UART Controller integrating Baud Gen, FIFOs, TX & RX.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

module uart_top #(
    parameter int DBIT       = 8,   // Data bits
    parameter int SB_TICK    = 16,  // Stop bit ticks
    parameter int FIFO_W     = 4,   // FIFO depth = 2^4 = 16
    parameter int DVSR_WIDTH = 11   // Baud rate divisor width
)(
    input  wire                  clk,
    input  wire                  rst_n,
    
    // Serial Line Interface
    input  wire                  rx,
    output wire                  tx,
    
    // Processor Bus Interface
    input  wire                  rd_uart,
    input  wire                  wr_uart,
    input  wire [DBIT-1:0]       wdata,
    output wire [DBIT-1:0]       rdata,
    
    // Configuration Registers
    input  wire [DVSR_WIDTH-1:0] dvsr,
    input  wire [1:0]            parity_mode,
    input  wire                  stop_bits,
    
    // Status & Error Flags
    output wire                  tx_full,
    output wire                  rx_empty,
    output wire                  tx_empty,
    output wire                  rx_full,
    output wire                  frame_error,
    output wire                  parity_error
);

    wire       tick;
    wire       tx_done_tick;
    wire       rx_done_tick;
    wire       tx_fifo_empty;
    wire       tx_fifo_not_empty;
    wire [DBIT-1:0] tx_fifo_out;
    wire [DBIT-1:0] rx_data_out;
    wire       tx_busy;

    assign tx_empty          = tx_fifo_empty;
    assign tx_fifo_not_empty = ~tx_fifo_empty;

    // Baud Rate Generator
    baud_generator #(.DVSR_WIDTH(DVSR_WIDTH)) u_baud_gen (
        .clk(clk),
        .rst_n(rst_n),
        .dvsr(dvsr),
        .tick(tick)
    );

    // TX FIFO
    uart_fifo #(
        .DATA_WIDTH(DBIT),
        .ADDR_WIDTH(FIFO_W)
    ) u_fifo_tx (
        .clk(clk),
        .rst_n(rst_n),
        .wr(wr_uart),
        .wdata(wdata),
        .full(tx_full),
        .rd(tx_done_tick),
        .rdata(tx_fifo_out),
        .empty(tx_fifo_empty)
    );

    // UART Transmitter
    uart_tx #(
        .DBIT(DBIT),
        .SB_TICK(SB_TICK)
    ) u_uart_tx (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_fifo_not_empty && !tx_busy),
        .s_tick(tick),
        .din(tx_fifo_out),
        .parity_mode(parity_mode),
        .tx_done_tick(tx_done_tick),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    // UART Receiver
    uart_rx #(
        .DBIT(DBIT),
        .SB_TICK(SB_TICK)
    ) u_uart_rx (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .s_tick(tick),
        .parity_mode(parity_mode),
        .rx_done_tick(rx_done_tick),
        .dout(rx_data_out),
        .frame_error(frame_error),
        .parity_error(parity_error)
    );

    // RX FIFO
    uart_fifo #(
        .DATA_WIDTH(DBIT),
        .ADDR_WIDTH(FIFO_W)
    ) u_fifo_rx (
        .clk(clk),
        .rst_n(rst_n),
        .wr(rx_done_tick),
        .wdata(rx_data_out),
        .full(rx_full),
        .rd(rd_uart),
        .rdata(rdata),
        .empty(rx_empty)
    );

endmodule
