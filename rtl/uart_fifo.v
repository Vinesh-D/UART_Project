// ============================================================================
// File Name    : uart_fifo.v
// Description  : Parameterized Synchronous FIFO for UART TX & RX buffers.
// Project      : UART Controller & UVM Verification Ecosystem
// ============================================================================

`timescale 1ns / 1ps

module uart_fifo #(
    parameter int DATA_WIDTH = 8,
    parameter int ADDR_WIDTH = 4  // DEPTH = 1 << ADDR_WIDTH (16)
)(
    input  wire                  clk,
    input  wire                  rst_n,
    
    // Write Interface
    input  wire                  wr,
    input  wire [DATA_WIDTH-1:0] wdata,
    output wire                  full,
    
    // Read Interface
    input  wire                  rd,
    output wire [DATA_WIDTH-1:0] rdata,
    output wire                  empty
);

    localparam int DEPTH = 1 << ADDR_WIDTH;

    reg [DATA_WIDTH-1:0] array_reg [0:DEPTH-1];
    reg [ADDR_WIDTH-1:0] w_ptr_reg, w_ptr_next;
    reg [ADDR_WIDTH-1:0] r_ptr_reg, r_ptr_next;
    reg                  full_reg, full_next;
    reg                  empty_reg, empty_next;

    // Memory Write
    always @(posedge clk) begin
        if (wr && !full_reg) begin
            array_reg[w_ptr_reg] <= wdata;
        end
    end

    // Memory Read
    assign rdata = array_reg[r_ptr_reg];

    // Pointer & Status Registers
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            w_ptr_reg <= {ADDR_WIDTH{1'b0}};
            r_ptr_reg <= {ADDR_WIDTH{1'b0}};
            full_reg  <= 1'b0;
            empty_reg <= 1'b1;
        end else begin
            w_ptr_reg <= w_ptr_next;
            r_ptr_reg <= r_ptr_next;
            full_reg  <= full_next;
            empty_reg <= empty_next;
        end
    end

    // Next State Logic
    always @(*) begin
        w_ptr_next = w_ptr_reg;
        r_ptr_next = r_ptr_reg;
        full_next  = full_reg;
        empty_next = empty_reg;

        case ({wr && !full_reg, rd && !empty_reg})
            2'b10: begin // Write
                w_ptr_next = w_ptr_reg + 1'b1;
                empty_next = 1'b0;
                if (w_ptr_next == r_ptr_reg) begin
                    full_next = 1 me1;
                end
            end

            2'b01: begin // Read
                r_ptr_next = r_ptr_reg + 1'b1;
                full_next  = 1'b0;
                if (r_ptr_next == w_ptr_reg) begin
                    empty_next = 1'b1;
                end
            end

            2'b11: begin // Simultaneous Write & Read
                w_ptr_next = w_ptr_reg + 1'b1;
                r_ptr_next = r_ptr_reg + 1'b1;
            end

            default: begin
                // Idle
            end
        endcase
    end

    assign full  = full_reg;
    assign empty = empty_reg;

endmodule
