# ModelSim / QuestaSim Compilation Script for UART Project
if {[file exists work]} {
    vdel -all -lib work
}
vlib work
vmap work work

vlog +acc -sv -f filelist.f
vlog +acc -sv +incdir+../uvm/sequence_item +incdir+../uvm/sequences +incdir+../uvm/driver +incdir+../uvm/monitor +incdir+../uvm/agent +incdir+../uvm/scoreboard +incdir+../uvm/coverage +incdir+../uvm/env +incdir+../uvm/tests ../uvm/package/uart_pkg.sv

echo "[COMPILE.DO] UART Compilation Completed Successfully."
