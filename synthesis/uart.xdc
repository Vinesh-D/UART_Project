## Xilinx Vivado Pin Constraints for UART Controller (Artix-7 XC7A35T)
set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 20.00 -waveform {0 10} [get_ports clk]

set_property -dict { PACKAGE_PIN V17  IOSTANDARD LVCMOS33 } [get_ports rst_n]
set_property -dict { PACKAGE_PIN B18  IOSTANDARD LVCMOS33 } [get_ports rx]
set_property -dict { PACKAGE_PIN A18  IOSTANDARD LVCMOS33 } [get_ports tx]

## Status LEDs
set_property -dict { PACKAGE_PIN U16  IOSTANDARD LVCMOS33 } [get_ports tx_full]
set_property -dict { PACKAGE_PIN E19  IOSTANDARD LVCMOS33 } [get_ports rx_empty]
set_property -dict { PACKAGE_PIN U19  IOSTANDARD LVCMOS33 } [get_ports frame_error]
set_property -dict { PACKAGE_PIN V19  IOSTANDARD LVCMOS33 } [get_ports parity_error]
