// ============================================================================
// File Name    : uart_tx.v
// Description  : UART Transmitter FSM & Shift Register with parity & stop bit options.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

module uart_tx #(
    parameter int DBIT = 8,   // Data bits
    parameter int SB_TICK = 16 // Ticks for 1 stop bit (32 for 2 stop bits)
)(
    input  wire           clk,
    input  wire           rst_n,
    input  wire           tx_start,
    input  wire           s_tick,      // 16x oversampling tick from baud gen
    input  wire [DBIT-1:0] din,
    input  wire [1:0]     parity_mode, // 00: None, 01: Odd, 10: Even
    output reg            tx_done_tick,
    output reg            tx,
    output wire           tx_busy
);

    localparam [2:0] 
        IDLE   = 3'b000,
        START  = 3'b001,
        DATA   = 3'b010,
        PARITY = 3'b011,
        STOP   = 3'b100;

    reg [2:0]  state_q, state_d;
    reg [3:0]  s_q, s_d;             // Oversampling tick counter (0..15)
    reg [2:0]  n_q, n_d;             // Data bit index (0..7)
    reg [DBIT-1:0] b_q, b_d;         // Data shift register
    reg        tx_q, tx_d;
    reg        parity_bit_q, parity_bit_d;

    assign tx_busy = (state_q != IDLE);

    // State & Data Registers
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q      <= IDLE;
            s_q          <= 4'd0;
            n_q          <= 3'd0;
            b_q          <= {DBIT{1'b0}};
            tx_q         <= 1'b1; // Idle high
            parity_bit_q <= 1'b0;
        end else begin
            state_q      <= state_d;
            s_q          <= s_d;
            n_q          <= n_d;
            b_q          <= b_d;
            tx_q         <= tx_d;
            parity_bit_q <= parity_bit_d;
        end
    end

    // FSM Next State Logic
    always @(*) begin
        state_d      = state_q;
        s_d          = s_q;
        n_d          = n_q;
        b_d          = b_q;
        tx_d         = tx_q;
        tx_done_tick = 1'b0;
        parity_bit_d = parity_bit_q;

        case (state_q)
            IDLE: begin
                tx_d = 1'b1;
                if (tx_start) begin
                    state_d      = START;
                    s_d          = 4'd0;
                    b_d          = din;
                    // Calculate Parity
                    if (parity_mode == 2'b01)      parity_bit_d = ~^din; // Odd parity
                    else if (parity_mode == 2'b10) parity_bit_d = ^din;  // Even parity
                end
            end

            START: begin
                tx_d = 1'b0; // Start bit = LOW
                if (s_tick) begin
                    if (s_q == 4'd15) begin
                        state_d = DATA;
                        s_d     = 4'd0;
                        n_d     = 3'd0;
                    end else begin
                        s_d = s_q + 1'b1;
                    end
                end
            end

            DATA: begin
                tx_d = b_q[0]; // LSB First
                if (s_tick) begin
                    if (s_q == 4'd15) begin
                        s_d = 4'd0;
                        b_d = b_q >> 1;
                        if (n_q == (DBIT - 1)) begin
                            if (parity_mode != 2'b00) begin
                                state_d = PARITY;
                            end else begin
                                state_d = STOP;
                            end
                        end else begin
                            n_d = n_q + 1'b1;
                        end
                    end else begin
                        s_d = s_q + 1'b1;
                    end
                end
            end

            PARITY: begin
                tx_d = parity_bit_q;
                if (s_tick) begin
                    if (s_q == 4'd15) begin
                        state_d = STOP;
                        s_d     = 4'd0;
                    end else begin
                        s_d = s_q + 1'b1;
                    end
                end
            end

            STOP: begin
                tx_d = 1'b1; // Stop bit = HIGH
                if (s_tick) begin
                    if (s_q == (SB_TICK - 1)) begin
                        state_d      = IDLE;
                        tx_done_tick = 1'b1;
                    end else begin
                        s_d = s_q + 1'b1;
                    end
                end
            end

            default: state_d = IDLE;
        endcase
    end

    always @(*) begin
        tx = tx_q;
    end

endmodule
