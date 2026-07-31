# Vivado Synthesis Script for UART Controller
create_project -force uart_synth ./Vivado_Project -part xc7a35tcpg236-1

read_verilog ../rtl/baud_generator.v
read_verilog ../rtl/uart_fifo.v
read_verilog ../rtl/uart_tx.v
read_verilog ../rtl/uart_rx.v
read_verilog ../rtl/uart_top.v

read_xdc ./uart.xdc

synth_design -top uart_top -part xc7a35tcpg236-1
report_utilization -file ../reports/synthesis_report.rpt
report_timing_summary -file ../reports/timing_report.rpt
