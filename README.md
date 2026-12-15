# Asynchronous FIFO

A synthesizable, parameterized **asynchronous (dual-clock) FIFO** in Verilog HDL. It safely moves data between a write clock domain and a read clock domain that are completely unrelated, using **Gray-coded pointers** and **two-flip-flop synchronizers** for clock-domain crossing (CDC).

Built as a Computer Architecture course project (Group 2) and taken through behavioral simulation, post-synthesis functional simulation and post-implementation timing simulation on an FPGA.

## Features

- Independent write and read clocks, each with its own active-low asynchronous reset
- Parameterized data width and depth (default: **16 words × 8 bits**)
- Gray-coded pointers, so only one bit changes per step across the domain boundary
- Two-stage (2-FF) synchronizers in each direction
- `full` and `empty` flags that are conservative, so overflow and underflow cannot occur
- Write/read enables are gated by the status flags both in the pointer controllers and at the top level
- Dual-port memory (synchronous write on `wr_clk`, synchronous read on `rd_clk`) that maps to distributed LUT RAM on FPGAs

## Repository structure

```
.
├── rtl/
│   ├── asynchronous_fifo.v     # Top module: wires controllers, memory and synchronizers
│   ├── wr_ptr_controller.v     # Write pointer (binary + Gray) and full detection
│   ├── rd_ptr_controller.v     # Read pointer (binary + Gray) and empty detection
│   ├── memory.v                # Dual-port register-bank memory
│   ├── b_to_g.v                # Binary-to-Gray converter
│   └── d_ff.v                  # Resettable register used for the synchronizers
├── testbench/
│   └── tb.v                    # Testbench with unrelated write/read clocks
├── fgpa_implementation_report/
│   └── GROUP-2.pdf             # Full project report (simulation, utilization, power)
└── README.md
```

## Architecture

```mermaid
flowchart LR
    subgraph WR["wr_clk domain"]
        WPC["wr_ptr_controller<br/>(binary + Gray, full)"]
    end
    subgraph RD["rd_clk domain"]
        RPC["rd_ptr_controller<br/>(binary + Gray, empty)"]
    end
    MEM[("memory<br/>2^ADDR_SIZE x WIDTH")]
    WPC -- "wr_ptr_mem" --> MEM
    RPC -- "rd_ptr_mem" --> MEM
    WPC -- "wr_ptr_gray -> 2-FF sync (rd_clk)" --> RPC
    RPC -- "rd_ptr_gray -> 2-FF sync (wr_clk)" --> WPC
```

Only the Gray-coded pointers cross between clock domains. Data goes through the memory, never through a synchronizer.

### How it works

**Pointers.** Each pointer is `ADDR_SIZE + 1` bits wide. The lower `ADDR_SIZE` bits address the memory and the extra MSB tracks wrap-around, which distinguishes full from empty when the address bits match. On every accepted operation the next binary pointer is computed once and converted to Gray code:

```
b_next = b + 1
g_next = (b_next >> 1) ^ b_next
```

**Synchronization.** Each Gray pointer passes through two cascaded `d_ff` instances clocked by the destination domain (four `d_ff` instances in total).

**Status flags.**

- `empty` (read domain): the local read pointer equals the synchronized write pointer.
- `full` (write domain): the local write pointer is exactly one buffer length ahead of the synchronized read pointer, tested by inverting the top two Gray bits of the write pointer and comparing with the synchronized read pointer.

Because the remote pointer is delayed by two destination-clock edges, a flag can stay asserted slightly longer than strictly necessary after space or data becomes available. This costs a little latency but keeps the FIFO safe.

**Operations.**

| Operation | Accepted when | Effect on active clock edge |
|-----------|---------------|-----------------------------|
| Write | `wr_en & ~full` | Stores `wr_data`, increments write pointers |
| Read | `rd_en & ~empty` | Registers the addressed word onto `rd_data`, increments read pointers |
| Reset | Local reset low | Clears the pointers and synchronizer stages of that domain |

## Module interface

### `asynchronous_fifo`

| Parameter | Default | Description |
|-----------|---------|-------------|
| `WIDTH` | 8 | Data width in bits |
| `ADDR_SIZE` | 4 | Address width; depth is `2^ADDR_SIZE` (16 words by default) |

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `wr_clk` | in | 1 | Write clock |
| `rd_clk` | in | 1 | Read clock |
| `wr_rst` | in | 1 | Write-domain reset, active low |
| `rd_rst` | in | 1 | Read-domain reset, active low |
| `wr_en` | in | 1 | Write enable |
| `rd_en` | in | 1 | Read enable |
| `wr_data` | in | `WIDTH` | Data to write |
| `rd_data` | out | `WIDTH` | Data read (valid after the accepting `rd_clk` edge; holds its value between reads) |
| `full` | out | 1 | FIFO full (write domain) |
| `empty` | out | 1 | FIFO empty (read domain) |

Depth must be a power of two.

### Instantiation example

```verilog
asynchronous_fifo #(.WIDTH(8), .ADDR_SIZE(4)) fifo (
    .wr_clk (wr_clk),
    .rd_clk (rd_clk),
    .wr_rst (wr_rst_n),
    .rd_rst (rd_rst_n),
    .wr_en  (wr_en),
    .rd_en  (rd_en),
    .wr_data(wr_data),
    .rd_data(rd_data),
    .full   (full),
    .empty  (empty)
);
```

## Simulation

The testbench in `testbench/tb.v` runs the FIFO with a fast write clock and a slower read clock, writes 20 random words (only when `full` is low), reads 20 words (only when `empty` is low), and dumps waveforms to `test.vcd`.

With [Icarus Verilog](https://steveicarus.github.io/iverilog/) and GTKWave:

```bash
iverilog -o sim rtl/*.v testbench/tb.v
vvp sim
gtkwave test.vcd
```

The design also works with Vivado (xsim), ModelSim/Questa, or any other Verilog simulator. Add everything in `rtl/` plus `testbench/tb.v`, with `tb` as the top module.

## Results

Detailed results are in [`fgpa_implementation_report/GROUP-2.pdf`](fgpa_implementation_report/GROUP-2.pdf).

**Verification.** The same test was run at three stages (behavioral, post-synthesis functional, post-implementation timing). All three reported `[SUCCESS] All 20 words matched perfectly.`

**Resource utilization (post-implementation):**

| Resource | Used | Available | Utilization |
|----------|------|-----------|-------------|
| LUT | 24 | 53,200 | 0.05% |
| LUTRAM | 6 | 17,400 | 0.03% |
| Flip-flop | 46 | 106,400 | 0.04% |
| I/O | 24 | 200 | 12.00% |
| BUFG | 2 | 32 | 6.25% |

**Power estimate:** 0.105 W total on-chip (0.104 W static, about 0.001 W dynamic), at low confidence. Treat it as an early estimate, not a board measurement.

**Timing constraints used in the report:** 20 ns write clock (50 MHz), 80 ns read clock (12.5 MHz), and a bidirectional `set_max_delay -datapath_only` of 20 ns between the two domains.

## Limitations and possible improvements

- Reset assertion is asynchronous and so is its release. For deployment-quality CDC design, release should be synchronized independently in each clock domain.
- The memory is not forced onto block RAM; for this small buffer, distributed RAM is used.
- The testbench demonstrates basic operation under unrelated clocks. A scoreboard-based self-checking flow, as described in the report, would make it a stronger regression test.

## Team

Group 2, Computer Architecture course project (September 2026):

- Satwik B Biradar
- Swarnava Pramanik
- Bandari Vagmisree Reddy
- Gowtham Krishna Katakam

## License

No license has been specified yet. Add one (for example MIT) if you want others to reuse the code.
