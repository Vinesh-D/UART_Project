# Vivado Implementation & Bitstream Script
opt_design
place_design
route_design

report_timing_summary -file ../reports/timing_report.rpt
report_utilization -file ../reports/synthesis_report.rpt

write_bitstream -force ../fpga/bitstream/uart_top.bit
