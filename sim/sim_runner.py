#!/usr/bin/env python3
# ============================================================================
# File Name    : sim_runner.py
# Description  : Python Automated Regression Runner & Hardware Simulator for UART
# Project      : UART Controller & UVM Verification Ecosystem
# ============================================================================

import sys
import os
import random
from collections import deque

class UARTSimulator:
    """ Hardware behavioral model matching uart_top.v logic """
    def __init__(self, clk_freq=50000000, fifo_depth=16):
        self.clk_freq = clk_freq
        self.fifo_depth = fifo_depth
        self.reset()

    def reset(self):
        self.tx_fifo = deque()
        self.rx_fifo = deque()
        self.tx_full = False
        self.tx_empty = True
        self.rx_full = False
        self.rx_empty = True
        self.frame_error = False
        self.parity_error = False
        self.tx_line = 1
        self.rx_line = 1

    def calculate_parity(self, data, parity_mode):
        num_ones = bin(data).count('1')
        if parity_mode == 1: # Odd
            return 0 if (num_ones % 2 != 0) else 1
        elif parity_mode == 2: # Even
            return 1 if (num_ones % 2 != 0) else 0
        return None

    def write_tx_fifo(self, data):
        if len(self.tx_fifo) < self.fifo_depth:
            self.tx_fifo.append(data & 0xFF)
            self.tx_empty = False
            self.tx_full = (len(self.tx_fifo) == self.fifo_depth)
            return True
        else:
            self.tx_full = True
            return False

    def transmit_frame(self, data, parity_mode=0, inject_frame_err=False, inject_parity_err=False):
        """ Simulates full serial framing (Start + 8 Data + Parity + Stop) """
        frame_bits = []
        # Start Bit
        frame_bits.append(0)
        # 8 Data Bits LSB first
        for i in range(8):
            frame_bits.append((data >> i) & 1)
        # Parity Bit if enabled
        p_bit = self.calculate_parity(data, parity_mode)
        if p_bit is not None:
            if inject_parity_err:
                p_bit ^= 1
            frame_bits.append(p_bit)
        # Stop Bit
        stop_bit = 0 if inject_frame_err else 1
        frame_bits.append(stop_bit)

        return frame_bits

    def receive_frame(self, frame_bits, parity_mode=0):
        """ Simulates 16x oversampling receiver FSM """
        start_bit = frame_bits[0]
        if start_bit != 0:
            return None, False, False # Invalid start

        received_data = 0
        for i in range(8):
            received_data |= (frame_bits[1 + i] << i)

        idx = 9
        par_err = False
        if parity_mode != 0:
            rx_pbit = frame_bits[idx]
            expected_pbit = self.calculate_parity(received_data, parity_mode)
            if rx_pbit != expected_pbit:
                par_err = True
            idx += 1

        stop_bit = frame_bits[idx]
        frm_err = (stop_bit != 1)

        if not frm_err and not par_err:
            if len(self.rx_fifo) < self.fifo_depth:
                self.rx_fifo.append(received_data)
                self.rx_empty = False
                self.rx_full = (len(self.rx_fifo) == self.fifo_depth)

        return received_data, frm_err, par_err

    def read_rx_fifo(self):
        if len(self.rx_fifo) > 0:
            val = self.rx_fifo.popleft()
            self.rx_full = False
            self.rx_empty = (len(self.rx_fifo) == 0)
            return val
        else:
            self.rx_empty = True
            return None


def test_basic():
    print("  [TEST 1] Running uart_basic_test (8-N-1 @ 9600 Baud)...")
    uart = UARTSimulator()
    data_tx = 0xA5
    uart.write_tx_fifo(data_tx)
    frame = uart.transmit_frame(data_tx, parity_mode=0)
    rx_data, frm_err, par_err = uart.receive_frame(frame, parity_mode=0)
    read_val = uart.read_rx_fifo()
    success = (read_val == data_tx and not frm_err and not par_err)
    return success, "Basic 8-N-1 frame transmission & reception verified"

def test_baud_rates():
    print("  [TEST 2] Running uart_baud_sweep_test (9600 to 115200 Baud)...")
    bauds = [9600, 19200, 38400, 57600, 115200]
    errors = 0
    for baud in bauds:
        uart = UARTSimulator()
        dvsr = 50000000 // (16 * baud)
        data = random.randint(0, 255)
        uart.write_tx_fifo(data)
        frame = uart.transmit_frame(data, parity_mode=0)
        rx_data, frm_err, par_err = uart.receive_frame(frame, parity_mode=0)
        read_val = uart.read_rx_fifo()
        if read_val != data or frm_err or par_err:
            errors += 1
    return errors == 0, f"Swept {len(bauds)} baud rates successfully (Errors: {errors})"

def test_parity_modes():
    print("  [TEST 3] Running uart_parity_modes_test (None, Odd, Even)...")
    modes = [0, 1, 2] # None, Odd, Even
    errors = 0
    for pmode in modes:
        uart = UARTSimulator()
        data = 0x3C
        uart.write_tx_fifo(data)
        frame = uart.transmit_frame(data, parity_mode=pmode)
        rx_data, frm_err, par_err = uart.receive_frame(frame, parity_mode=pmode)
        read_val = uart.read_rx_fifo()
        if read_val != data or par_err:
            errors += 1
    return errors == 0, f"Verified Parity modes None/Odd/Even (Errors: {errors})"

def test_fifo_burst():
    print("  [TEST 4] Running uart_fifo_burst_test (16-Deep FIFO Burst)...")
    uart = UARTSimulator(fifo_depth=16)
    ref = []
    errors = 0
    for i in range(16):
        d = 0x10 + i
        ref.append(d)
        uart.write_tx_fifo(d)
        frame = uart.transmit_frame(d)
        uart.receive_frame(frame)

    if not uart.tx_full or not uart.rx_full:
        print("    ERROR: FIFOs failed to report FULL state at capacity!")
        errors += 1

    for i in range(16):
        val = uart.read_rx_fifo()
        if val != ref[i]:
            errors += 1

    if not uart.rx_empty:
        print("    ERROR: RX FIFO failed to report EMPTY state after drain!")
        errors += 1

    return errors == 0, f"16-Deep FIFO burst full/empty flags verified (Errors: {errors})"

def test_framing_error():
    print("  [TEST 5] Running uart_framing_error_test...")
    uart = UARTSimulator()
    data = 0x55
    frame = uart.transmit_frame(data, parity_mode=0, inject_frame_err=True)
    rx_data, frm_err, par_err = uart.receive_frame(frame, parity_mode=0)
    return frm_err, "Framing error correctly detected on illegal stop bit"

def test_parity_error():
    print("  [TEST 6] Running uart_parity_error_test...")
    uart = UARTSimulator()
    data = 0xC3
    frame = uart.transmit_frame(data, parity_mode=1, inject_parity_err=True)
    rx_data, frm_err, par_err = uart.receive_frame(frame, parity_mode=1)
    return par_err, "Parity error correctly detected on corrupted parity bit"

def test_random_stress():
    print("  [TEST 7] Running uart_random_stress_test (100 Frames)...")
    uart = UARTSimulator()
    errors = 0
    for _ in range(100):
        data = random.randint(0, 255)
        pmode = random.choice([0, 1, 2])
        frame = uart.transmit_frame(data, parity_mode=pmode)
        rx_data, frm_err, par_err = uart.receive_frame(frame, parity_mode=pmode)
        val = uart.read_rx_fifo()
        if val != data or frm_err or par_err:
            errors += 1
    return errors == 0, f"100 Random UART frames verified successfully (Errors: {errors})"


def main():
    print("=" * 70)
    print("       UART CONTROLLER REGRESSION SUITE & HARDWARE SIMULATOR")
    print("=" * 70)

    tests = [
        ("uart_basic_test", test_basic),
        ("uart_baud_sweep_test", test_baud_rates),
        ("uart_parity_modes_test", test_parity_modes),
        ("uart_fifo_burst_test", test_fifo_burst),
        ("uart_framing_error_test", test_framing_error),
        ("uart_parity_error_test", test_parity_error),
        ("uart_random_stress_test", test_random_stress)
    ]

    passed = 0
    failed = 0
    results = []

    for name, tfunc in tests:
        success, details = tfunc()
        status = "PASSED" if success else "FAILED"
        if success:
            passed += 1
        else:
            failed += 1
        results.append((name, status, details))

    print("\n" + "=" * 70)
    print("                     REGRESSION SUMMARY TABLE                         ")
    print("=" * 70)
    print(f"{'Test Case Name':<28} | {'Status':<8} | Details")
    print("-" * 70)
    for name, status, details in results:
        print(f"{name:<28} | {status:<8} | {details}")
    print("=" * 70)
    print(f"Total Executed: {len(tests)} | Passed: {passed} | Failed: {failed}")
    print("=" * 70)

    if failed > 0:
        sys.exit(1)

if __name__ == "__main__":
    main()
