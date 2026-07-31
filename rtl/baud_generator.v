// ============================================================================
// File Name    : baud_generator.v
// Description  : Programmable Baud Rate Generator producing 16x oversampling ticks.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

module baud_generator #(
    parameter int DVSR_WIDTH = 11 // Divisor width for up to 2047 divisor count
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire [DVSR_WIDTH-1:0] dvsr, // Divisor = clk_freq / (16 * baud_rate)
    output wire                  tick  // 16x Oversampling pulse tick
);

    reg [DVSR_WIDTH-1:0] counter_q, counter_d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter_q <= {DVSR_WIDTH{1'b0}};
        end else begin
            counter_q <= counter_d;
        end
    end

    always @(*) begin
        if (counter_q == dvsr) begin
            counter_d = {DVSR_WIDTH{1'b0}};
        end else begin
            counter_d = counter_q + 1'b1;
        end
    end

    assign tick = (counter_q == dvsr);

endmodule
