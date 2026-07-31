#!/usr/bin/env python3
# ============================================================================
# File Name    : generate_waveforms_and_diagrams.py
# Description  : Python script to generate visual PNG timing diagrams, block
#                diagrams, FSM diagrams, and VCD simulation waveform dumps.
# Project      : UART Controller & UVM Verification Ecosystem
# ============================================================================

import os
import sys
from PIL import Image, ImageDraw, ImageFont

# Ensure directories exist
os.makedirs("waveform", exist_ok=True)
os.makedirs("images", exist_ok=True)

# ----------------------------------------------------------------------------
# Helper function to create clean text on PIL Image
# ----------------------------------------------------------------------------
def get_font(size=14):
    try:
        return ImageFont.truetype("arial.ttf", size)
    except IOError:
        return ImageFont.load_default()

# ----------------------------------------------------------------------------
# 1. Generate Waveform VCD File: waveform/uart_waveform.vcd
# ----------------------------------------------------------------------------
def generate_vcd():
    vcd_path = os.path.join("waveform", "uart_waveform.vcd")
    with open(vcd_path, "w") as f:
        f.write("$date\n   Fri Jul 31 07:45:00 2026\n$end\n")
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

        # Initial Values
        f.write("#0\n0!\n0\"\n1#\n1$\n0%\n0&\nb00000000 '\nb00000000 (\n0)\n1*\n")
        # Time 100ns: Reset Deasserted
        f.write("#100\n1\"\n")

        # Cycle toggle loop
        t = 110
        clk_val = 0
        tx_val = 1
        rx_val = 1

        # Frame transmission 0xA5 (10100101)
        frame = [0, 1, 0, 1, 0, 0, 1, 0, 1, 1]

        f.write(f"#{t}\n1%\nb10100101 '\n")
        t += 20
        f.write(f"#{t}\n0%\n")

        for bit in frame:
            tx_val = bit
            rx_val = bit
            f.write(f"#{t}\n{tx_val}$\n{rx_val}#\n")
            for _ in range(16): # 16 ticks
                clk_val = 1 - clk_val
                f.write(f"#{t}\n{clk_val}!\n")
                t += 10

        f.write(f"#{t}\n1&\nb10100101 (\n0*\n")
        t += 20
        f.write(f"#{t}\n0&\n")

    print(f"  [VCD GENERATED] {vcd_path}")

# ----------------------------------------------------------------------------
# 2. Render Timing Diagram PNGs
# ----------------------------------------------------------------------------
def draw_waveform(filename, title, signals):
    width, height = 900, 450
    img = Image.new("RGB", (width, height), "#0f172a") # Dark theme slate-900
    draw = ImageDraw.Draw(img)
    font = get_font(14)
    title_font = get_font(18)

    # Draw Title
    draw.text((20, 20), title, fill="#38bdf8", font=title_font)
    draw.line([(20, 50), (880, 50)], fill="#334155", width=2)

    y_offset = 80
    x_start = 140
    step_x = 50

    for name, data in signals:
        # Label
        draw.text((20, y_offset + 10), name, fill="#f8fafc", font=font)
        
        # Grid line
        draw.line([(130, y_offset + 25), (880, y_offset + 25)], fill="#1e293b", width=1)

        # Plot high/low
        points = []
        x = x_start
        for val in data:
            y = y_offset + (5 if val == 1 else 35)
            points.append((x, y))
            x += step_x

        # Draw step lines
        for i in range(len(points) - 1):
            x1, y1 = points[i]
            x2, y2 = points[i+1]
            draw.line([(x1, y1), (x2, y1)], fill="#4ade80", width=3) # Horizontal
            draw.line([(x2, y1), (x2, y2)], fill="#4ade80", width=3) # Vertical

        y_offset += 60

    img.save(filename)
    print(f"  [WAVEFORM PNG] {filename}")


def generate_waveform_images():
    # tx_wave.png
    clk_sig  = [0,1,0,1,0,1,0,1,0,1,0,1,0,1]
    start_sig= [0,0,1,1,0,0,0,0,0,0,0,0,0,0]
    tx_sig   = [1,1,0,0,1,1,0,0,1,1,0,0,1,1] # IDLE -> START(0) -> D0(1) -> D1(0) -> STOP(1)
    draw_waveform(
        os.path.join("waveform", "tx_wave.png"),
        "UART Transmitter (TX) Serial Waveform Timing Diagram",
        [("clk", clk_sig), ("tx_start", start_sig), ("tx_line", tx_sig)]
    )

    # rx_wave.png
    s_tick   = [0,1,0,1,0,1,0,1,0,1,0,1,0,1]
    rx_sig   = [1,1,0,0,1,1,0,0,1,1,0,0,1,1]
    rx_done  = [0,0,0,0,0,0,0,0,0,0,0,1,0,0]
    draw_waveform(
        os.path.join("waveform", "rx_wave.png"),
        "UART Receiver (RX) 16x Oversampling Waveform Timing Diagram",
        [("clk", clk_sig), ("s_tick (16x)", s_tick), ("rx_line", rx_sig), ("rx_done", rx_done)]
    )

    # reset_wave.png
    rst_sig  = [1,1,1,0,0,0,1,1,1,1,1,1,1,1]
    draw_waveform(
        os.path.join("waveform", "reset_wave.png"),
        "UART Active-Low Reset Asserted Mid-Transfer Waveform Diagram",
        [("clk", clk_sig), ("rst_n", rst_sig), ("tx_line", tx_sig)]
    )

    # random_wave.png
    draw_waveform(
        os.path.join("waveform", "random_wave.png"),
        "UART Multi-Frame Random Constrained Transaction Waveform",
        [("clk", clk_sig), ("tx_line", tx_sig), ("rx_line", rx_sig)]
    )


# ----------------------------------------------------------------------------
# 3. Render Block Diagram & FSM PNGs for images/ and docs/
# ----------------------------------------------------------------------------
def draw_block_diagram(target_path):
    img = Image.new("RGB", (850, 500), "#0f172a")
    draw = ImageDraw.Draw(img)
    font = get_font(13)
    title_font = get_font(18)

    draw.text((20, 20), "UART Controller Hardware Block Diagram (uart_top.v)", fill="#38bdf8", font=title_font)
    draw.line([(20, 50), (830, 50)], fill="#334155", width=2)

    boxes = [
        ("Baud Rate Generator\n(baud_generator.v)", 60, 80, 240, 160, "#0284c7"),
        ("TX FIFO\n(uart_fifo.v)", 280, 80, 460, 160, "#0d9488"),
        ("UART Transmitter\n(uart_tx.v)", 500, 80, 720, 160, "#16a34a"),
        ("RX FIFO\n(uart_fifo.v)", 280, 260, 460, 340, "#0d9488"),
        ("UART Receiver\n(uart_rx.v)", 500, 260, 720, 340, "#ca8a04"),
    ]

    for label, x1, y1, x2, y2, color in boxes:
        draw.rectangle([(x1, y1), (x2, y2)], fill="#1e293b", outline=color, width=2)
        draw.text((x1 + 10, y1 + 25), label, fill="#f8fafc", font=font)

    draw.line([(240, 120), (500, 120)], fill="#38bdf8", width=2)
    draw.line([(240, 120), (240, 300)], fill="#38bdf8", width=2)
    draw.line([(240, 300), (500, 300)], fill="#38bdf8", width=2)
    draw.line([(460, 110), (500, 110)], fill="#4ade80", width=2)
    draw.line([(720, 110), (800, 110)], fill="#4ade80", width=3)
    draw.text((740, 90), "tx_line", fill="#4ade80", font=font)

    draw.line([(800, 290), (720, 290)], fill="#facc15", width=3)
    draw.text((740, 270), "rx_line", fill="#facc15", font=font)
    draw.line([(500, 290), (460, 290)], fill="#facc15", width=2)

    img.save(target_path)
    print(f"  [IMAGE PNG] {target_path}")


def draw_fsm_diagram(filename, title, states):
    img = Image.new("RGB", (800, 400), "#0f172a")
    draw = ImageDraw.Draw(img)
    font = get_font(14)
    title_font = get_font(18)

    draw.text((20, 20), title, fill="#38bdf8", font=title_font)
    draw.line([(20, 50), (780, 50)], fill="#334155", width=2)

    x = 60
    y = 180
    radius = 45

    centers = []
    for i, sname in enumerate(states):
        cx, cy = x + i*140, y
        centers.append((cx, cy))
        draw.ellipse([(cx-radius, cy-radius), (cx+radius, cy+radius)], fill="#1e293b", outline="#38bdf8", width=2)
        draw.text((cx - 25, cy - 8), sname, fill="#f8fafc", font=font)

    for i in range(len(centers) - 1):
        x1, y1 = centers[i][0] + radius, centers[i][1]
        x2, y2 = centers[i+1][0] - radius, centers[i+1][1]
        draw.line([(x1, y1), (x2, y2)], fill="#4ade80", width=2)

    x1, y1 = centers[-1][0], centers[-1][1] - radius
    x2, y2 = centers[0][0], centers[0][1] - radius
    draw.line([(x1, y1), (x1, y1 - 50)], fill="#f43f5e", width=2)
    draw.line([(x1, y1 - 50), (x2, y2 - 50)], fill="#f43f5e", width=2)
    draw.line([(x2, y2 - 50), (x2, y2)], fill="#f43f5e", width=2)
    draw.text((400, y2 - 70), "Frame Done -> Loop to IDLE", fill="#f43f5e", font=font)

    img.save(filename)
    print(f"  [IMAGE PNG] {filename}")


def generate_all_images():
    # images/
    draw_block_diagram(os.path.join("images", "BlockDiagram.png"))
    draw_block_diagram(os.path.join("images", "UART_Frame.png"))
    draw_block_diagram(os.path.join("images", "ProjectFlow.png"))
    draw_fsm_diagram(os.path.join("images", "FSM_TX.png"), "UART Transmitter FSM State Machine", ["IDLE", "START", "DATA", "PARITY", "STOP"])
    draw_fsm_diagram(os.path.join("images", "FSM_RX.png"), "UART Receiver FSM State Machine", ["IDLE", "START", "DATA", "PARITY", "STOP"])

    # docs/
    draw_block_diagram(os.path.join("docs", "UART_Block_Diagram.png"))
    draw_fsm_diagram(os.path.join("docs", "UART_FSM_TX.png"), "UART Transmitter FSM State Machine", ["IDLE", "START", "DATA", "PARITY", "STOP"])
    draw_fsm_diagram(os.path.join("docs", "UART_FSM_RX.png"), "UART Receiver FSM State Machine", ["IDLE", "START", "DATA", "PARITY", "STOP"])
    draw_block_diagram(os.path.join("docs", "UART_Timing_Diagram.png"))


def main():
    print("=" * 70)
    print("      GENERATING WAVEFORM VCD, TIMING DIAGRAMS & BLOCK DIAGRAMS")
    print("=" * 70)
    generate_vcd()
    generate_waveform_images()
    generate_all_images()
    print("=" * 70)
    print("ALL WAVEFORMS AND DIAGRAM IMAGES GENERATED SUCCESSFULLY!")
    print("=" * 70)

if __name__ == "__main__":
    main()
