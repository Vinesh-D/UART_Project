# ============================================================================
# File Name    : Makefile
# Description  : Build & Verification Automation for UART Project
# Project      : UART Controller & UVM Verification Ecosystem
# ============================================================================

PYTHON := python

.PHONY: all compile sim sim_python regression clean help

all: sim_python

help:
	@echo "================================================================="
	@echo "               UART Controller Makefile                          "
	@echo "================================================================="
	@echo "  make compile     : Compile RTL & UVM/SV Testbenches with ModelSim"
	@echo "  make sim         : Run UVM uart_regression_test via ModelSim"
	@echo "  make sim_python  : Run standalone automated Python regression runner"
	@echo "  make wave        : Launch waveform viewer"
	@echo "  make clean       : Remove build, log, and simulation outputs"
	@echo "================================================================="

compile:
	@echo "[BUILD] Compiling RTL and Testbench with compile.do..."
	@vsim -c -do compile.do

sim: compile
	@echo "[SIM] Running UVM simulation with run.do..."
	@vsim -c -do run.do

sim_python:
	@echo "[SIM-PY] Running Python regression suite..."
	@$(PYTHON) sim_runner.py

wave:
	@echo "[WAVE] Opening wave viewer with waves.do..."
	@vsim -do waves.do

clean:
	@echo "[CLEAN] Removing output artifacts..."
	@rm -rf work transcript *.wlf *.vcd *.log *.out *.pyc
	@echo "[CLEAN] Complete."
