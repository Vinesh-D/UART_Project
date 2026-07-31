// ============================================================================
// File Name    : uart_tb.sv
// Description  : Standalone SystemVerilog Testbench for UART Controller.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

import uart_tasks_pkg::*;

module uart_tb;

    localparam int DBIT   = 8;
    localparam int DVSR_W = 11;

    logic clk;

    // Clock Generation (50 MHz = 20ns period)
    initial begin
        clk = 0;
        forever #10ns clk = ~clk;
    end

    // Interface
    uart_interface #(.DBIT(DBIT), .DVSR_W(DVSR_W)) intf(.clk(clk));

    // RTL Top Instantiation
    uart_top #(
        .DBIT(DBIT),
        .SB_TICK(16),
        .FIFO_W(4),
        .DVSR_WIDTH(DVSR_W)
    ) u_uart_top (
        .clk(intf.clk),
        .rst_n(intf.rst_n),
        .rx(intf.rx),
        .tx(intf.tx),
        .rd_uart(intf.rd_uart),
        .wr_uart(intf.wr_uart),
        .wdata(intf.wdata),
        .rdata(intf.rdata),
        .dvsr(intf.dvsr),
        .parity_mode(intf.parity_mode),
        .stop_bits(intf.stop_bits),
        .tx_full(intf.tx_full),
        .rx_empty(intf.rx_empty),
        .tx_empty(intf.tx_empty),
        .rx_full(intf.rx_full),
        .frame_error(intf.frame_error),
        .parity_error(intf.parity_error)
    );

    // SVA Assertions Binding
    uart_assertions #(.DBIT(DBIT)) u_sva (
        .clk(intf.clk),
        .rst_n(intf.rst_n),
        .rx(intf.rx),
        .tx(intf.tx),
        .wr_uart(intf.wr_uart),
        .rd_uart(intf.rd_uart),
        .tx_full(intf.tx_full),
        .rx_empty(intf.rx_empty),
        .frame_error(intf.frame_error),
        .parity_error(intf.parity_error)
    );

    // Test Sequence
    initial begin
        intf.rst_n       = 1'b0;
        intf.rx          = 1'b1; // Serial line idle HIGH
        intf.rd_uart     = 1'b0;
        intf.wr_uart     = 1'b0;
        intf.wdata       = 8'h00;
        intf.dvsr        = 11'd325; // 9600 Baud at 50MHz
        intf.parity_mode = 2'b00;   // No Parity
        intf.stop_bits   = 1'b0;    // 1 Stop bit

        #100ns;
        intf.rst_n = 1'b1;
        #100ns;

        $display("[TB] Launching Standalone SystemVerilog UART Test...");

        // Loopback Test: Transmit byte via TX FIFO
        @(posedge clk);
        intf.wr_uart = 1'b1;
        intf.wdata   = 8'hA5;
        @(posedge clk);
        intf.wr_uart = 1'b0;

        #2ms; // Wait for serial transmission
        $display("[TB] Standalone SV Test Complete.");
        $finish;
    end

    initial begin
        $dumpfile("uart_waveform.vcd");
        $dumpvars(0, uart_tb);
    end

endmodule
