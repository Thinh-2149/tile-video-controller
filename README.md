# Tile Video Controller

[Interactive demo](https://thinh-2149.github.io/tile-video-controller/) · [Verification runs](../../actions)

An 8 × 6 tile map indexes built-in 8 × 8 patterns scaled into 80 × 80 pixel regions. Raster timing spans 800 × 525 clocks with 640 × 480 active pixels, active-low sync and black blanking. The RTL emits digital RGB444; no physical interface is assumed. The design uses synchronous active-high reset on the rising clock edge.

## Block diagram

```mermaid
flowchart LR
  A["Raster counters"]
  B["Tile memory"]
  C["Pattern lookup"]
  D["RGB and sync"]
  A --> B --> C --> D
```

## Signal interface

| Signal | Direction | Behavior |
| --- | --- | --- |
| scan_enable | Input | Advance one pixel |
| tile_write, tile_address, tile_pattern | Input | Update one tile |
| x, y | Output | Raster coordinates |
| active, hsync, vsync, rgb | Output | Visible-region flag, sync and RGB444 |

## Verification

Tile programming, scan timing, blanking and wrap across all 420,000 pixels of a frame.

The live demo uses an interactive browser model. Its recorded testbench sample table uses the Icarus Verilog VCD. GitHub Actions retains the full VCD, sample JSON, and Yosys synthesis log.

## Reproduce locally

With Icarus Verilog, Yosys and Node.js installed, run the following from this directory.

```sh
iverilog -g2012 -s test -o simulation rtl.sv test.sv
vvp simulation
yosys -p 'read_verilog -sv rtl.sv; synth -top circuit; check -assert; stat'
node build.cjs
```

Open `dist/index.html` to see the demo with recorded RTL samples. The checked-in `index.html` also opens offline.
