# Sobel Edge Detector

A streaming Verilog design that turns RGB pixels into a binary edge map, one pixel per clock.

## Datapath

1. **RGB → grayscale without multipliers**: the luma `Y ≈ 0.299R + 0.587G + 0.114B` is approximated
   with shifts and adds only:
   `Y = (R>>2) + (R>>5) + (G>>1) + (G>>4) + (B>>3) − (B>>6)`.
2. **3×3 window from line buffers**: two row-length shift-register line buffers plus a 3-pixel shift
   register give the nine pixels of the current 3×3 window every cycle.
3. **Sobel Gx / Gy**: the horizontal and vertical Sobel kernels are computed with adds and shifts.
4. **Threshold**: each output is 255 when the gradient is at least 100, else 0.
5. **Valid-window control**: counters raise `enable` only when a full 3×3 window is ready, and lower it
   at row boundaries where the window would wrap around.

## Results

Verified in RTL and gate-level simulation (Design Compiler netlist) and in Vivado simulation.

| Horizontal edges (Gx) | Vertical edges (Gy) |
|---|---|
| ![Gx](images/cat_after_sobel_x.png) | ![Gy](images/cat_after_sobel_y.png) |

## Files

- `rtl/Edge.v`: top module `Edge` and the parameterized `LineBuffer`
