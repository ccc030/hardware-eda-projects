# CNN Convolution Accelerator

A Verilog accelerator for two 3 × 3 convolution layers of a CNN, run on a 224 × 224 input image
(zero-padded to 226 × 226). Each layer produces 64 output feature maps.

## Architecture (`rtl/HW5.v`)

- **4 input channels in parallel**: each channel streams through its own two row-length line buffers
  plus a 3-pixel shift register, giving a 3 × 3 window every clock.
- **4 PE groups = 4 output channels at once**: each group convolves all 4 input windows with its own
  3 × 3 kernels, so **144 multiply-accumulates** (4 inputs × 4 outputs × 9) run in parallel each cycle.
  The 4 per-channel results are summed with a balanced adder tree.
- **Weight loading**: kernel weights are shifted into registers over the first 9 cycles.
- **Channel accumulation**: partial sums for more than 4 input channels are accumulated across passes
  (`partial_in` → `temp_sum`).
- **Bias + ReLU** are applied to the final sum, and a layer-select signal picks the fixed-point bits
  written to each output pixel.

## Results (TSMC 16nm ADFP, Synopsys Design Compiler)

| Metric | Value |
|---|---|
| Clock | 100 MHz (10 ns), timing met |
| Cell area | 48.8K µm² (≈65K cells) |
| Verification | All 64 feature maps of both layers match between RTL and gate-level simulation |

Sample output feature maps from gate-level simulation:

| Layer 1 | | | |
|---|---|---|---|
| ![](images/L1img1.png) | ![](images/L1img4.png) | ![](images/L1img11.png) | ![](images/L1img22.png) |

| Layer 2 | | | |
|---|---|---|---|
| ![](images/L2img3.png) | ![](images/L2img7.png) | ![](images/L2img18.png) | ![](images/L2img24.png) |
