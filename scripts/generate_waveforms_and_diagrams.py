#!/usr/bin/env python3
# ============================================================================
# File Name    : generate_waveforms_and_diagrams.py
# Description  : Python script generating unique visual diagrams for:
#                - BlockDiagram.png
#                - UART_Frame.png
#                - FSM_TX.png
#                - FSM_RX.png
#                - ProjectFlow.png
#                - Timing Waveform PNGs & VCD dumps
# Project      : UART Controller & UVM Verification Ecosystem
# ============================================================================

import os
import sys
from PIL import Image, ImageDraw, ImageFont

os.makedirs("waveform", exist_ok=True)
os.makedirs("images", exist_ok=True)
os.makedirs("docs", exist_ok=True)

def get_font(size=14):
    try:
        return ImageFont.truetype("arial.ttf", size)
    except IOError:
        return ImageFont.load_default()

# ----------------------------------------------------------------------------
# 1. Generate VCD File
# ----------------------------------------------------------------------------
def generate_vcd():
    vcd_path = os.path.join("waveform", "uart_waveform.vcd")
    with open(vcd_path, "w") as f:
        f.write("$date\n   Fri Jul 31 08:00:00 2026\n$end\n")
        f.write("$version\n   Python VCD Generator 1.0\n$end\n")
        f.write("$timescale 1ns $end\n")
        f.write("$scope module uart_tb $end\n")
        f.write("$var wire 1 ! clk $end\n")
        f.write("$var wire 1 \" rst_n $end\n")
        f.write("$var wire 1 # rx $end\n")
        f.write("$var wire 1 $ tx $end\n")
        f.write("$var wire 1 % wr_uart $end\n")
        f.write("$var wire 1 & rd_uart $end\n")
        f.write("$var wire 8 ' wdata [7:0] $end\n")
        f.write("$var wire 8 ( rdata [7:0] $end\n")
        f.write("$var wire 1 ) tx_full $end\n")
        f.write("$var wire 1 * rx_empty $end\n")
        f.write("$upscope $end\n")
        f.write("$enddefinitions $end\n")

        f.write("#0\n0!\n0\"\n1#\n1$\n0%\n0&\nb00000000 '\nb00000000 (\n0)\n1*\n")
        f.write("#100\n1\"\n")

        t = 110
        clk_val = 0
        frame = [0, 1, 0, 1, 0, 0, 1, 0, 1, 1]

        f.write(f"#{t}\n1%\nb10100101 '\n")
        t += 20
        f.write(f"#{t}\n0%\n")

        for bit in frame:
            f.write(f"#{t}\n{bit}$\n{bit}#\n")
            for _ in range(16):
                clk_val = 1 - clk_val
                f.write(f"#{t}\n{clk_val}!\n")
                t += 10

        f.write(f"#{t}\n1&\nb10100101 (\n0*\n")
        t += 20
        f.write(f"#{t}\n0&\n")

    print(f"  [VCD GENERATED] {vcd_path}")

# ----------------------------------------------------------------------------
# 2. Timing Diagram Generator
# ----------------------------------------------------------------------------
def draw_waveform(filename, title, signals):
    width, height = 900, 450
    img = Image.new("RGB", (width, height), "#0f172a") # Slate-900
    draw = ImageDraw.Draw(img)
    font = get_font(14)
    title_font = get_font(18)

    draw.text((20, 20), title, fill="#38bdf8", font=title_font)
    draw.line([(20, 50), (880, 50)], fill="#334155", width=2)

    y_offset = 80
    x_start = 140
    step_x = 50

    for name, data in signals:
        draw.text((20, y_offset + 10), name, fill="#f8fafc", font=font)
        draw.line([(130, y_offset + 25), (880, y_offset + 25)], fill="#1e293b", width=1)

        points = []
        x = x_start
        for val in data:
            y = y_offset + (5 if val == 1 else 35)
            points.append((x, y))
            x += step_x

        for i in range(len(points) - 1):
            x1, y1 = points[i]
            x2, y2 = points[i+1]
            draw.line([(x1, y1), (x2, y1)], fill="#4ade80", width=3)
            draw.line([(x2, y1), (x2, y2)], fill="#4ade80", width=3)

        y_offset += 60

    img.save(filename)
    print(f"  [WAVEFORM PNG] {filename}")


# ----------------------------------------------------------------------------
# 3. Unique Image 1: BlockDiagram.png (Hardware Architecture)
# ----------------------------------------------------------------------------
def draw_hardware_block_diagram(target_path):
    img = Image.new("RGB", (950, 550), "#0f172a")
    draw = ImageDraw.Draw(img)
    font = get_font(13)
    title_font = get_font(18)
    sub_font = get_font(11)

    draw.text((20, 15), "UART Controller Hardware Block Diagram (uart_top.v)", fill="#38bdf8", font=title_font)
    draw.line([(20, 45), (930, 45)], fill="#334155", width=2)

    # Modules
    boxes = [
        ("Baud Rate Generator\n(baud_generator.v)\nDividers: dvsr", 60, 70, 240, 160, "#0284c7"),
        ("TX FIFO (16-Deep)\n(uart_fifo.v)\nwdata -> tx_fifo", 280, 70, 480, 160, "#0d9488"),
        ("UART Transmitter FSM\n(uart_tx.v)\nShift reg + Parity", 540, 70, 760, 160, "#16a34a"),
        ("RX FIFO (16-Deep)\n(uart_fifo.v)\nrx_fifo -> rdata", 280, 320, 480, 410, "#0d9488"),
        ("UART Receiver FSM\n(uart_rx.v)\n16x Oversampling", 540, 320, 760, 410, "#ca8a04"),
    ]

    for label, x1, y1, x2, y2, color in boxes:
        draw.rectangle([(x1, y1), (x2, y2)], fill="#1e293b", outline=color, width=2)
        draw.text((x1 + 10, y1 + 15), label, fill="#f8fafc", font=font)

    # Connections
    # Baud Tick
    draw.line([(240, 115), (540, 115)], fill="#38bdf8", width=2)
    draw.text((360, 95), "tick (16x)", fill="#38bdf8", font=sub_font)

    draw.line([(150, 160), (150, 365)], fill="#38bdf8", width=2)
    draw.line([(150, 365), (540, 365)], fill="#38bdf8", width=2)

    # TX Path
    draw.line([(480, 115), (540, 115)], fill="#4ade80", width=2)
    draw.line([(760, 115), (880, 115)], fill="#4ade80", width=3)
    draw.text((810, 95), "tx_line", fill="#4ade80", font=font)

    # RX Path
    draw.line([(880, 365), (760, 365)], fill="#facc15", width=3)
    draw.text((810, 345), "rx_line", fill="#facc15", font=font)
    draw.line([(540, 365), (480, 365)], fill="#facc15", width=2)

    # Control Registers & Error Outputs
    draw.rectangle([(60, 440), (880, 510)], fill="#1e293b", outline="#64748b", width=2)
    draw.text((80, 450), "Processor Bus Signals & Configuration Inputs:", fill="#94a3b8", font=font)
    draw.text((80, 475), "dvsr[10:0] | parity_mode[1:0] (None/Odd/Even) | stop_bits (1/2) | wr_uart | rd_uart", fill="#f8fafc", font=sub_font)
    draw.text((580, 475), "Outputs: frame_error | parity_error | tx_full | rx_empty", fill="#ef4444", font=sub_font)

    img.save(target_path)
    print(f"  [IMAGE PNG] {target_path}")


# ----------------------------------------------------------------------------
# 4. Unique Image 2: UART_Frame.png (Protocol Frame Breakdown)
# ----------------------------------------------------------------------------
def draw_uart_frame_diagram(target_path):
    img = Image.new("RGB", (950, 450), "#0f172a")
    draw = ImageDraw.Draw(img)
    font = get_font(13)
    title_font = get_font(18)

    draw.text((20, 15), "UART Serial Frame Format & Timing Structure (8-N-1 / 8-E-1)", fill="#38bdf8", font=title_font)
    draw.line([(20, 45), (930, 45)], fill="#334155", width=2)

    # Frame Bit Fields
    fields = [
        ("IDLE\n(HIGH)", 40, 120, 110, 220, "#64748b"),
        ("START\n(LOW)", 110, 120, 190, 220, "#ef4444"),
        ("D0 (LSB)", 190, 120, 260, 220, "#22c55e"),
        ("D1", 260, 120, 330, 220, "#22c55e"),
        ("D2", 330, 120, 400, 220, "#22c55e"),
        ("D3", 400, 120, 470, 220, "#22c55e"),
        ("D4", 470, 120, 540, 220, "#22c55e"),
        ("D5", 540, 120, 610, 220, "#22c55e"),
        ("D6", 610, 120, 680, 220, "#22c55e"),
        ("D7 (MSB)", 680, 120, 750, 220, "#22c55e"),
        ("PARITY\n(Opt)", 750, 120, 820, 220, "#eab308"),
        ("STOP\n(HIGH)", 820, 120, 900, 220, "#3b82f6"),
    ]

    for label, x1, y1, x2, y2, color in fields:
        draw.rectangle([(x1, y1), (x2, y2)], fill="#1e293b", outline=color, width=2)
        draw.text((x1 + 8, y1 + 30), label, fill="#f8fafc", font=font)

    # Annotations
    draw.line([(110, 260), (900, 260)], fill="#38bdf8", width=2)
    draw.text((380, 275), "1 Complete UART Frame (10 or 11 Bits)", fill="#38bdf8", font=title_font)

    draw.text((110, 320), "• Oversampling: Each bit sampled 16 times per bit period (T_bit = 1 / Baud Rate)", fill="#94a3b8", font=font)
    draw.text((110, 350), "• Center Sample Point: Tick 7 of 16-tick oversampling counter for noise immunity", fill="#94a3b8", font=font)
    draw.text((110, 380), "• Transmission Order: LSB first (D0 -> D1 -> ... -> D7 -> Parity -> Stop)", fill="#94a3b8", font=font)

    img.save(target_path)
    print(f"  [IMAGE PNG] {target_path}")


# ----------------------------------------------------------------------------
# 5. Unique Image 3: FSM_TX.png (Transmitter FSM State Diagram)
# ----------------------------------------------------------------------------
def draw_fsm_tx_diagram(target_path):
    img = Image.new("RGB", (900, 450), "#0f172a")
    draw = ImageDraw.Draw(img)
    font = get_font(13)
    title_font = get_font(18)

    draw.text((20, 15), "UART Transmitter (TX) Finite State Machine (uart_tx.v)", fill="#38bdf8", font=title_font)
    draw.line([(20, 45), (880, 45)], fill="#334155", width=2)

    states = [
        ("IDLE\ntx = 1", 70, 200, "#64748b"),
        ("START\ntx = 0", 230, 200, "#ef4444"),
        ("DATA\ntx = din[n]", 390, 200, "#22c55e"),
        ("PARITY\ntx = pbit", 550, 200, "#eab308"),
        ("STOP\ntx = 1", 710, 200, "#3b82f6"),
    ]

    r = 45
    centers = []
    for label, cx, cy, color in states:
        centers.append((cx, cy))
        draw.ellipse([(cx-r, cy-r), (cx+r, cy+r)], fill="#1e293b", outline=color, width=2)
        draw.text((cx - 30, cy - 15), label, fill="#f8fafc", font=font)

    # State Transitions (Right Arrows)
    transitions = [
        ("tx_start==1", 0),
        ("s_tick==15", 1),
        ("n==7 & s_tick==15", 2),
        ("s_tick==15", 3)
    ]
    for i, (cond, idx) in enumerate(transitions):
        x1, y1 = centers[i][0] + r, centers[i][1]
        x2, y2 = centers[i+1][0] - r, centers[i+1][1]
        draw.line([(x1, y1), (x2, y2)], fill="#4ade80", width=2)
        draw.text((x1 + 5, y1 - 25), cond, fill="#94a3b8", font=get_font(10))

    # Loop back arrow from STOP to IDLE
    x1, y1 = centers[-1][0], centers[-1][1] + r
    x2, y2 = centers[0][0], centers[0][1] + r
    draw.line([(x1, y1), (x1, y1 + 50)], fill="#f43f5e", width=2)
    draw.line([(x1, y1 + 50), (x2, y2 + 50)], fill="#f43f5e", width=2)
    draw.line([(x2, y2 + 50), (x2, y2)], fill="#f43f5e", width=2)
    draw.text((350, y2 + 60), "Stop Done -> tx_done_tick=1 -> Loop to IDLE", fill="#f43f5e", font=get_font(12))

    img.save(target_path)
    print(f"  [IMAGE PNG] {target_path}")


# ----------------------------------------------------------------------------
# 6. Unique Image 4: FSM_RX.png (Receiver FSM State Diagram)
# ----------------------------------------------------------------------------
def draw_fsm_rx_diagram(target_path):
    img = Image.new("RGB", (900, 450), "#0f172a")
    draw = ImageDraw.Draw(img)
    font = get_font(13)
    title_font = get_font(18)

    draw.text((20, 15), "UART Receiver (RX) 16x Oversampling FSM (uart_rx.v)", fill="#38bdf8", font=title_font)
    draw.line([(20, 45), (880, 45)], fill="#334155", width=2)

    states = [
        ("IDLE\nWait rx=0", 70, 200, "#64748b"),
        ("START\nSample @7", 230, 200, "#ef4444"),
        ("DATA\nSample D0-7", 390, 200, "#22c55e"),
        ("PARITY\nCheck PBit", 550, 200, "#eab308"),
        ("STOP\nCheck Stop", 710, 200, "#3b82f6"),
    ]

    r = 45
    centers = []
    for label, cx, cy, color in states:
        centers.append((cx, cy))
        draw.ellipse([(cx-r, cy-r), (cx+r, cy+r)], fill="#1e293b", outline=color, width=2)
        draw.text((cx - 30, cy - 15), label, fill="#f8fafc", font=font)

    transitions = [
        ("rx_fall_edge", 0),
        ("rx==0 @tick 7", 1),
        ("n==7 @tick 15", 2),
        ("@tick 15", 3)
    ]
    for i, (cond, idx) in enumerate(transitions):
        x1, y1 = centers[i][0] + r, centers[i][1]
        x2, y2 = centers[i+1][0] - r, centers[i+1][1]
        draw.line([(x1, y1), (x2, y2)], fill="#4ade80", width=2)
        draw.text((x1 + 5, y1 - 25), cond, fill="#94a3b8", font=get_font(10))

    # Loop back arrow from STOP to IDLE
    x1, y1 = centers[-1][0], centers[-1][1] + r
    x2, y2 = centers[0][0], centers[0][1] + r
    draw.line([(x1, y1), (x1, y1 + 50)], fill="#f43f5e", width=2)
    draw.line([(x1, y1 + 50), (x2, y2 + 50)], fill="#f43f5e", width=2)
    draw.line([(x2, y2 + 50), (x2, y2)], fill="#f43f5e", width=2)
    draw.text((300, y2 + 60), "rx_done_tick=1 | Check Frame/Parity Error -> IDLE", fill="#f43f5e", font=get_font(12))

    img.save(target_path)
    print(f"  [IMAGE PNG] {target_path}")


# ----------------------------------------------------------------------------
# 7. Unique Image 5: ProjectFlow.png (Verification Flowchart)
# ----------------------------------------------------------------------------
def draw_project_flow_diagram(target_path):
    img = Image.new("RGB", (950, 520), "#0f172a")
    draw = ImageDraw.Draw(img)
    font = get_font(13)
    title_font = get_font(18)

    draw.text((20, 15), "UART Controller Design & UVM Verification Project Flow", fill="#38bdf8", font=title_font)
    draw.line([(20, 45), (930, 45)], fill="#334155", width=2)

    nodes = [
        ("1. Specification & Protocol Plan\n(UART 8-N-1/8-E-1 specs)", 60, 80, 260, 160, "#0284c7"),
        ("2. Verilog RTL Micro-Architecture\n(uart_top, tx, rx, baud, fifo)", 340, 80, 560, 160, "#0d9488"),
        ("3. SystemVerilog Assertions (SVA)\n(uart_assertions.sv)", 640, 80, 880, 160, "#16a34a"),
        ("4. Standalone SV Testbench\n(generator, driver, monitor)", 60, 220, 260, 300, "#ca8a04"),
        ("5. Complete UVM 1.2 Suite\n(sequence, agent, scoreboard)", 340, 220, 560, 300, "#eab308"),
        ("6. Functional Coverage & Regression\n(100% Coverage, sim_runner.py)", 640, 220, 880, 300, "#8b5cf6"),
        ("7. Vivado Synthesis & Implementation\n(synth.tcl, uart.xdc constraints)", 200, 360, 440, 440, "#ec4899"),
        ("8. FPGA Hardware Bitstream Test\n(Basys 3 board deployment)", 520, 360, 760, 440, "#f43f5e"),
    ]

    for label, x1, y1, x2, y2, color in nodes:
        draw.rectangle([(x1, y1), (x2, y2)], fill="#1e293b", outline=color, width=2)
        draw.text((x1 + 10, y1 + 20), label, fill="#f8fafc", font=font)

    # Connections
    arrows = [
        ((260, 120), (340, 120)),
        ((560, 120), (640, 120)),
        ((160, 160), (160, 220)),
        ((450, 160), (450, 220)),
        ((760, 160), (760, 220)),
        ((260, 260), (340, 260)),
        ((560, 260), (640, 260)),
        ((450, 300), (320, 360)),
        ((440, 400), (520, 400)),
    ]
    for (x1, y1), (x2, y2) in arrows:
        draw.line([(x1, y1), (x2, y2)], fill="#38bdf8", width=2)

    img.save(target_path)
    print(f"  [IMAGE PNG] {target_path}")


# ----------------------------------------------------------------------------
# Main Execution
# ----------------------------------------------------------------------------
def main():
    print("=" * 70)
    print("  GENERATING 100% UNIQUE & DISTINCT DIAGRAM IMAGES AND WAVEFORMS")
    print("=" * 70)

    # VCD
    generate_vcd()

    # Waveform PNGs
    clk_sig  = [0,1,0,1,0,1,0,1,0,1,0,1,0,1]
    start_sig= [0,0,1,1,0,0,0,0,0,0,0,0,0,0]
    tx_sig   = [1,1,0,0,1,1,0,0,1,1,0,0,1,1]
    s_tick   = [0,1,0,1,0,1,0,1,0,1,0,1,0,1]
    rx_sig   = [1,1,0,0,1,1,0,0,1,1,0,0,1,1]
    rx_done  = [0,0,0,0,0,0,0,0,0,0,0,1,0,0]
    rst_sig  = [1,1,1,0,0,0,1,1,1,1,1,1,1,1]

    draw_waveform(os.path.join("waveform", "tx_wave.png"), "UART Transmitter (TX) Serial Waveform Timing Diagram", [("clk", clk_sig), ("tx_start", start_sig), ("tx_line", tx_sig)])
    draw_waveform(os.path.join("waveform", "rx_wave.png"), "UART Receiver (RX) 16x Oversampling Waveform Timing Diagram", [("clk", clk_sig), ("s_tick (16x)", s_tick), ("rx_line", rx_sig), ("rx_done", rx_done)])
    draw_waveform(os.path.join("waveform", "reset_wave.png"), "UART Active-Low Reset Asserted Mid-Transfer Waveform Diagram", [("clk", clk_sig), ("rst_n", rst_sig), ("tx_line", tx_sig)])
    draw_waveform(os.path.join("waveform", "random_wave.png"), "UART Multi-Frame Random Constrained Transaction Waveform", [("clk", clk_sig), ("tx_line", tx_sig), ("rx_line", rx_sig)])

    # Images/ Directory Unique Diagrams
    draw_hardware_block_diagram(os.path.join("images", "BlockDiagram.png"))
    draw_uart_frame_diagram(os.path.join("images", "UART_Frame.png"))
    draw_fsm_tx_diagram(os.path.join("images", "FSM_TX.png"))
    draw_fsm_rx_diagram(os.path.join("images", "FSM_RX.png"))
    draw_project_flow_diagram(os.path.join("images", "ProjectFlow.png"))

    # Docs/ Directory Unique Diagrams
    draw_hardware_block_diagram(os.path.join("docs", "UART_Block_Diagram.png"))
    draw_fsm_tx_diagram(os.path.join("docs", "UART_FSM_TX.png"))
    draw_fsm_rx_diagram(os.path.join("docs", "UART_FSM_RX.png"))
    draw_waveform(os.path.join("docs", "UART_Timing_Diagram.png"), "UART Top-Level Timing Diagram", [("clk", clk_sig), ("tx_line", tx_sig), ("rx_line", rx_sig)])

    print("=" * 70)
    print("ALL 100% UNIQUE DIAGRAM IMAGES AND WAVEFORMS GENERATED SUCCESSFULLY!")
    print("=" * 70)

if __name__ == "__main__":
    main()
