# Waveform Formatting Script for UART Simulation
add wave -position insertpoint sim:/uart_tb/intf/*
add wave -position insertpoint sim:/uart_tb/u_uart_top/*
add wave -position insertpoint sim:/uart_tb/u_uart_top/u_uart_tx/*
add wave -position insertpoint sim:/uart_tb/u_uart_top/u_uart_rx/*
configure wave -namecolwidth 220
configure wave -valuecolwidth 100
wave refresh
