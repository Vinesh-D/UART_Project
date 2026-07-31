## Timing Constraints for UART Controller
create_clock -name clk -period 20.000 [get_ports clk]

set_input_delay -clock clk -max 3.000 [get_ports rx]
set_input_delay -clock clk -min 1.000 [get_ports rx]

set_output_delay -clock clk -max 3.000 [get_ports tx]
set_output_delay -clock clk -min 1.000 [get_ports tx]
