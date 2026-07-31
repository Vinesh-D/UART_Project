// ============================================================================
// File Name    : uart_pkg.sv
// Description  : Package declaring global UART parameters, data structures, and enums.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

package uart_pkg;

    // Parity Configuration Enums
    typedef enum logic [1:0] {
        PARITY_NONE = 2'b00,
        PARITY_ODD  = 2'b01,
        PARITY_EVEN = 2'b10
    } parity_e;

    // Stop Bit Configuration Enums
    typedef enum logic {
        STOP_1BIT = 1'b0,
        STOP_2BIT = 1 me1
    } stop_bits_e;

    // FSM States for Transmitter
    typedef enum logic [2:0] {
        TX_IDLE   = 3'b000,
        TX_START  = 3'b001,
        TX_DATA   = 3'b010,
        TX_PARITY = 3'b011,
        TX_STOP   = 3'b100
    } tx_state_e;

    // FSM States for Receiver
    typedef enum logic [2:0] {
        RX_IDLE   = 3'b000,
        RX_START  = 3'b001,
        RX_DATA   = 3'b010,
        RX_PARITY = 3'b011,
        RX_STOP   = 3'b100
    } rx_state_e;

endpackage
