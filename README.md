# Synchronous FIFO Design and Verification

A parameterizable synchronous FIFO (First-In-First-Out buffer) implemented in Verilog HDL, 
with a self-checking testbench to verify functional correctness.

## Overview

FIFOs are a foundational building block in digital design, used for buffering data between 
modules, managing throughput mismatches, and interfacing between different parts of a system. 
This project implements an 8-deep, 8-bit-wide synchronous FIFO and verifies it through 
simulation rather than just visual inspection of waveforms.

## Design

- **Architecture:** Single clock domain, memory-array based FIFO
- **Depth:** 8 entries (parameterizable)
- **Width:** 8 bits (parameterizable)
- **Flags:** `full` and `empty`, implemented using an extra MSB on the read/write pointers 
  to disambiguate the full vs. empty wraparound condition — a classic FIFO design subtlety.
- **Reset:** Active-low, synchronous to clock edge

## Verification

The testbench (`fifo_tb.v`) is self-checking — it doesn't rely on manually reading waveforms 
to determine pass/fail. It covers:

1. **Reset behavior** — confirms FIFO is empty after reset
2. **Fill test** — writes until full, confirms `full` flag asserts correctly
3. **Overflow protection** — attempts a write while full, confirms it's safely ignored
4. **Drain test** — reads until empty, confirms `empty` flag asserts correctly
5. **Underflow protection** — attempts a read while empty, confirms it's safely ignored

All five checks pass:
### Waveform

The waveform above shows: `wr_data` being written in sequence (A0–A7), `full` asserting once 
the FIFO reaches capacity, the blocked write attempt (`FF`) being ignored, and `rd_data` reading 
back the exact same sequence in order — confirming correct FIFO ordering.
## How to Run

Requires [Icarus Verilog](http://bleyer.org/icarus/) (`iverilog` + `vvp`).

```bash
iverilog -o fifo_sim fifo.v fifo_tb.v
vvp fifo_sim
```

This compiles the design and testbench, runs the simulation, and prints test results to 
the console. It also generates `fifo.vcd`, a waveform file viewable in 
[GTKWave](http://gtkwave.sourceforge.net/).

## Files

| File | Description |
|---|---|
| `fifo.v` | FIFO RTL design |
| `fifo_tb.v` | Self-checking testbench |
| `.gitignore` | Excludes generated/compiled files from version control |

## What This Demonstrates

- RTL design fundamentals (pointers, memory arrays, flag logic)
- Testbench-driven verification, not just visual waveform inspection
- Understanding of classic FIFO edge cases (full/empty disambiguation, overflow/underflow protection)

## Author

Sailaja Kiranmai Cherukuri
