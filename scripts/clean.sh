#!/bin/bash
# Shell Script to clean build artifacts
echo "[CLEAN.SH] Removing temporary build logs and simulation outputs..."
rm -rf sim/work sim/transcript sim/*.wlf sim/*.vcd sim/*.log sim/*.out
rm -rf reports/*.log waveform/*.vcd
echo "[CLEAN.SH] Cleanup finished."
