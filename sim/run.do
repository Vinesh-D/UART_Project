# ModelSim / QuestaSim Simulation Execution DO File
do compile.do
vsim -c -do "run -all; quit" uart_tb +UVM_TESTNAME=uart_regression_test
