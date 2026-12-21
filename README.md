# FPGA VGA arcade game

A Basys 3 spaceship game implemented in VHDL. Four directional buttons move the ship, the center button fires, and an on-screen counter tracks remaining lives. The board drives the display directly.

## Design

```mermaid
flowchart LR
    T["VGA timing"] -->|Pixel coordinates| G["Game graphics"]
    T -->|Pixel coordinates| L["Lives display"]
    G -->|Lives count| L
    L --> M["RGB selector"]
    G --> M
    M -->|Pixel enable| R["RGB register"]
```

The [top level](src/pong_top_st.vhd) selects the lives overlay inside its display region and game graphics elsewhere. The graphics module handles movement, collisions, explosions and respawn.

## Open in Vivado

1. Create an RTL project for the Basys 3 board or the exact FPGA part on your board.
2. Add [VGA timing](src/vga_sync.vhd), [lives display](src/lives_disp.vhd), [game logic](src/pong_graph_st.vhd) and [top level](src/pong_top_st.vhd) as VHDL-2008 sources in that order. Set `pong_top_st` as the design top.
3. Add [the board constraints](constraints/basys3.xdc). Check the board revision and pin assignments before implementation. Reset is active high on V17.
4. Run synthesis and implementation. Inspect design rule checks, utilization and timing before generating a bitstream.

## Timing regression

The clock constraint specifies 100 MHz. A pixel enable every fourth cycle yields 25 MHz. The current counters use 800 periods per line and 524 lines per frame, giving approximately 59.64 Hz. The visible region is 640 × 480.

From the repository root with GHDL installed, run

```sh
ghdl -a --std=08 src/vga_sync.vhd src/lives_disp.vhd src/pong_graph_st.vhd src/pong_top_st.vhd sim/tb_vga_sync.vhd
ghdl -e --std=08 pong_top_st
ghdl -e --std=08 tb_vga_sync
ghdl -r --std=08 tb_vga_sync --assert-level=error
```

The [testbench](sim/tb_vga_sync.vhd) checks reset, the divide-by-four enable, active video, both sync windows and wrap to the next frame. It captures the existing raster timing. Game behavior, timing closure and monitor compatibility require separate checks.

## Source history

The [original files](https://github.com/adamdiaz313-collab/fpga-vga-arcade-game/tree/50830459f1054d526eaade4ac549ae399616fe1c) were stored on the constraints branch. The organized copies retain the logic and pin assignments, with filename headings and separators converted to comments.
