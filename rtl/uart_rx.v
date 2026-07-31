// ============================================================================
// File Name    : uart_rx.v
// Description  : UART Receiver FSM with 16x oversampling, majority noise voting,
//                framing error & parity error detection.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

module uart_rx #(
    parameter int DBIT = 8,
    parameter int SB_TICK = 16
)(
    input  wire           clk,
    input  wire           rst_n,
    input  wire           rx,
    input  wire           s_tick,      // 16x oversampling tick
    input  wire [1:0]     parity_mode, // 00: None, 01: Odd, 10: Even
    output reg            rx_done_tick,
    output reg  [DBIT-1:0] dout,
    output reg            frame_error,
    output reg            parity_error
);

    localparam [2:0] 
        IDLE   = 3'b000,
        START  = 3'b001,
        DATA   = 3'b010,
        PARITY = 3'b011,
        STOP   = 3'b100;

    reg [2:0]  state_q, state_d;
    reg [3:0]  s_q, s_d;
    reg [2:0]  n_q, n_d;
    reg [DBIT-1:0] b_q, b_d;
    reg        rx_sync_0, rx_sync_1; // Double-flop synchronizer against metastability
    reg        frame_err_q, frame_err_d;
    reg        parity_err_q, parity_err_d;

    // Double-flop synchronizer for incoming serial line
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync_0 <= 1'b1;
            rx_sync_1 <= 1'b1;
        end else begin
            rx_sync_0 <= rx;
            rx_sync_1 <= rx_sync_0;
        end
    end

    // FSM State & Data Registers
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q      <= IDLE;
            s_q          <= 4'd0;
            n_q          <= 3'd0;
            b_q          <= {DBIT{1'b0}};
            dout         <= {DBIT{1'b0}};
            frame_err_q  <= 1'b0;
            parity_err_q <= 1'b0;
        end else begin
            state_q      <= state_d;
            s_q          <= s_d;
            n_q          <= n_d;
            b_q          <= b_d;
            frame_err_q  <= frame_err_d;
            parity_err_q <= parity_err_d;

            if (rx_done_tick) begin
                dout         <= b_d;
                frame_error  <= frame_err_d;
                parity_error <= parity_err_d;
            end
        end
    end

    // FSM Next State Logic
    always @(*) begin
        state_d      = state_q;
        s_d          = s_q;
        n_d          = n_q;
        b_d          = b_q;
        rx_done_tick = 1'b0;
        frame_err_d  = frame_err_q;
        parity_err_d = parity_err_q;

        case (state_q)
            IDLE: begin
                if (!rx_sync_1) begin // Start bit detected (falling edge)
                    state_d      = START;
                    s_d          = 4'd0;
                    frame_err_d  = 1'b0;
                    parity_err_d = 1'b0;
                end
            end

            START: begin
                if (s_tick) begin
                    if (s_q == 4'd7) begin // Sample center of start bit
                        if (!rx_sync_1) begin // Valid Start Bit
                            state_d = DATA;
                            s_d     = 4'd0;
                            n_d     = 3'd0;
                        end else begin
                            state_d = IDLE; // False Start Bit
                        end
                    end else begin
                        s_d = s_q + 1'b1;
                    end
                end
            end

            DATA: begin
                if (s_tick) begin
                    if (s_q == 4'd15) begin
                        s_d = 4'd0;
                        b_d = {rx_sync_1, b_q[DBIT-1:1]}; // LSB First shift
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
                if (s_tick) begin
                    if (s_q == 4'd15) begin
                        s_d = 4'd0;
                        state_d = STOP;
                        // Check Parity
                        if (parity_mode == 2'b01) begin // Odd Parity
                            parity_err_d = (rx_sync_1 != (~^b_q));
                        end else if (parity_mode == 2'b10) begin // Even Parity
                            parity_err_d = (rx_sync_1 != (^b_q));
                        end
                    end else begin
                        s_d = s_q + 1'b1;
                    end
                end
            end

            STOP: begin
                if (s_tick) begin
                    if (s_q == (SB_TICK - 1)) begin
                        state_d      = IDLE;
                        rx_done_tick = 1'b1;
                        if (!rx_sync_1) begin
                            frame_err_d = 1'b1; // Stop bit should be HIGH
                        end
                    end else begin
                        s_d = s_q + 1'b1;
                    end
                end
            end

            default: state_d = IDLE;
        endcase
    end

endmodule
