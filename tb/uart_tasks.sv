// ============================================================================
// File Name    : uart_tasks.sv
// Description  : Helper tasks for serial frame injection, reading, and baud math.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

package uart_tasks_pkg;

    // Task to send a serial frame bit-by-bit into the RX line
    task automatic send_serial_frame(
        ref logic rx_line,
        input logic [7:0] data,
        input logic [1:0] parity_mode,
        input realtime bit_period
    );
        logic parity_bit;
        if (parity_mode == 2'b01)      parity_bit = ~^data; // Odd
        else if (parity_mode == 2'b10) parity_bit = ^data;  // Even
        else                           parity_bit = 1'b0;

        // Start Bit
        rx_line = 1'b0;
        #bit_period;

        // 8 Data Bits (LSB First)
        for (int i = 0; i < 8; i++) begin
            rx_line = data[i];
            #bit_period;
        end

        // Parity Bit if enabled
        if (parity_mode != 2'b00) begin
            rx_line = parity_bit;
            #bit_period;
        end

        // Stop Bit
        rx_line = 1'b1;
        #bit_period;
    endtask

endpackage
