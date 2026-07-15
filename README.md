# Smart Traffic Light Controller with Emergency Vehicle Priority

A Verilog HDL implementation of a 4-way intersection traffic light controller, built on a synchronous Finite State Machine (FSM). The controller manages standard Red → Green → Yellow cycling and preempts normal operation to grant immediate priority clearance to an emergency vehicle (ambulance) approaching from any direction.

Designed and simulated in **Xilinx Vivado**, targeting an Artix-7 FPGA (`xc7a100tcsg324-1`, e.g. Nexys A7-100T).

## Features

- **FSM-based control** — 5 states: `NS_GREEN`, `NS_YELLOW`, `EW_GREEN`, `EW_YELLOW`, `AMBULANCE`
- **Emergency override** — asserting any of the 4 ambulance inputs immediately preempts the normal cycle and forces an all-red safety interval before granting the emergency direction a green light
- **Priority arbitration** — if multiple emergency inputs are asserted simultaneously, North > East > South > West priority resolves the conflict
- **Clock division** — a 100 MHz board clock is divided down to a ~1 Hz FSM clock via a dedicated counter module
- **RGB-style LED output** — 16 onboard LEDs map to Red/Yellow/Green/Blue indicators per direction (Blue flags "emergency active" on that approach)

## Repository Structure

```
.
├── src/
│   ├── traffic_top.v      # Top-level module — wires clock divider + FSM to board I/O
│   ├── traffic_fsm.v      # Core FSM: state transitions, timing, output logic
│   └── clock_div.v        # 100 MHz -> ~1 Hz clock divider
├── sim/
│   └── tb_traffic.v       # Testbench: normal cycling + all 4 emergency cases + priority conflict test
├── constraints/
│   └── traffic.xdc        # Pin constraints (clock, reset, switches, LEDs)
├── docs/
│   ├── Project_Report.docx
│   └── Presentation.pptx
└── README.md
```

## Module Overview

| Module         | Description |
|----------------|--------------|
| `traffic_top`  | Top-level wrapper. Connects `CLK100MHZ`, `btn_resetn`, 4 ambulance switches (`sw_amb`), and drives 16 LEDs. |
| `traffic_fsm`  | 3-bit state register with a timed counter. Normal phases hold for a parameterized number of clock ticks (10 for green, 5 for yellow); any nonzero ambulance input forces an immediate transition into the `AMBULANCE` state. |
| `clock_div`    | Divides the 100 MHz input clock down to ~1 Hz so state transitions are human-visible on hardware. |

## I/O Summary

**Inputs**
- `CLK100MHZ` — board clock
- `btn_resetn` — active-low reset
- `sw_amb[3:0]` — emergency vehicle detect switches, one per direction (N/E/S/W)

**Outputs**
- `led[15:0]` — 4 LEDs per direction (Red, Yellow, Green, Blue) × 4 directions

## Simulation

Testbench `sim/tb_traffic.v` instantiates `traffic_fsm` directly and exercises:
1. Reset and normal NS/EW cycling
2. Each of the 4 single-direction emergency cases
3. A simultaneous North + East conflict to verify priority arbitration

Run in Vivado: add `src/` and `sim/` to a project, set `tb_traffic` as the simulation top, and launch behavioral simulation. Or simulate standalone with any Verilog simulator (Icarus Verilog, ModelSim, etc.) that supports `$display`/`$stop`.

## Building for Hardware

1. Create a new Vivado RTL project targeting your Artix-7 board.
2. Add all files in `src/` as design sources and `constraints/traffic.xdc` as the constraints file.
3. Set `traffic_top` as the top module.
4. Run Synthesis → Implementation → Generate Bitstream, then program the board.

## Notes

- `.gitignore` excludes Vivado's auto-generated project artifacts (`.cache`, `.runs`, `.sim`, `.ip_user_files`, `.hw`, webtalk logs, etc.) — only hand-written sources, constraints, and documentation are tracked.

## Acknowledgments

This was developed as a group semester project for the Digital System Design course. This repository is maintained by **Aafia Azhar**, covering [describe your specific contribution here, e.g. FSM design & emergency priority logic / testbench / documentation], with credit to teammates Anoosha Ikram and Areej Aftab for their contributions to the original coursework.
