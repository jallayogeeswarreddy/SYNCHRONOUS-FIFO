
# Synchronous FIFO Design Using Verilog

## Overview

This project implements an 8-bit wide, 8-depth synchronous FIFO (First-In First-Out) using Verilog HDL.

The design consists of three main modules:
- **mod_a:** Input-side data registration and write control.
- **FIFO_8_8:** FIFO memory, read/write pointers, and full/empty flag generation.
- **mod_b:** FSM-based output-side read control.

A top-level module integrates all three components.

## Design Specifications

| Parameter | Value |
|---|---|
| FIFO Type | Synchronous FIFO |
| Data Width | 8 bits |
| FIFO Depth | 8 locations |
| Memory Capacity | 64 bits |
| Read Pointer | 4 bits |
| Write Pointer | 4 bits |
| Clock | Single clock |
| Reset | Active-high synchronous reset |
| HDL | Verilog |

## Architecture

```text
          data_in[7:0]
                |
                v
             mod_a
                |
                | data_to_fifo
                v
             FIFO_8_8
                |
                | fifo_data_out
                v
              mod_b
                |
                v
          data_out[7:0]
```

The top module connects the input controller, FIFO, and output controller.

## FIFO Implementation

The FIFO uses an 8-location memory array with 8-bit data storage.

### Read and Write Pointers

Both pointers are 4 bits wide.

- Lower 3 bits select one of the 8 memory locations.
- The most significant bit tracks pointer wraparound.

### Empty Condition

The FIFO is empty when both pointers are equal.

```verilog
assign empty = (w_ptr == r_ptr);
```

### Full Condition

The FIFO is full when the pointer MSBs differ and the lower three bits are equal.

```verilog
assign full =
    (w_ptr[3] != r_ptr[3]) &&
    (w_ptr[2:0] == r_ptr[2:0]);
```

## FSM-Based Read Control

The `mod_b` module contains three states:

1. IDLE
2. S1
3. DATA_STATE

Read enable is asserted in DATA_STATE only when the FIFO is not empty.

## Repository Structure

```text
synchronous-fifo-verilog/
|
|-- src/
|   |-- fifo_8_8.v
|   |-- mod_a.v
|   |-- mod_b.v
|   |-- top.v
|
|-- tb/
|   |-- fifo_8_8_tb.v
|   |-- top_tb.sv
|
|-- README.md
```

## Verification

The design was simulated using:

- Icarus Verilog
- EDA Playground
- EPWave waveform viewer

### Simulation Result

| Metric | Result |
|---|---|
| Cycles checked | 125 |
| Errors | 0 |
| Simulation result | PASS |

The simulation transcript reported:

```text
Cycles checked: 125
Errors: 0
RESULT: PASS
```

A VCD waveform was also generated and inspected using EPWave.

## Tools Used

- Verilog HDL
- Icarus Verilog
- EDA Playground
- EPWave
- GitHub

## Author

Jalla Yogeeswar Reddy
## Simulation Waveform

The following waveform shows the synchronous FIFO
design during simulation using Icarus Verilog and EPWave.

![Synchronous FIFO Waveform](waveforms/top_level_fifo_waveform.png)
