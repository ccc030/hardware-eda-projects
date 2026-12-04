# Pipelining & Clock-Gating Study

The same signed datapath, `d = (a ± b) × c` (8-bit inputs, 16-bit output), is built three ways and
compared after synthesis with Synopsys Design Compiler and power analysis with PrimeTime.

| Version | Idea |
|---|---|
| Non-pipelined | Add/subtract and multiply in one combinational path |
| 2-stage pipeline (`rtl/hw2_pipe.v`) | Stage 1 registers `a ± b`; stage 2 multiplies by `c` |
| Clock-gated pipeline (`rtl/hw2_clock.v`) | Stage-1 registers are clocked only when `c ≠ 0`; the enable is captured on the falling clock edge so the gated clock has no glitches |

## Results

| Version | Cell area (µm²) | Latency (ns) | Total power, PrimeTime (W) |
|---|---:|---:|---:|
| Non-pipelined | 119.8 | 0.30 | 3.53e-6 |
| 2-stage pipeline | 141.3 | 0.57 | 1.02e-5 |
| Clock-gated pipeline | 157.1 | 0.57 | 7.86e-6 |

- Pipelining adds registers, so area and latency grow; the benefit is a shorter critical path per stage, which allows a faster clock.
- Clock gating removes clock power from idle registers: **about 23% lower power** than the
  ungated pipeline, at the cost of a little extra area for the gating logic.
