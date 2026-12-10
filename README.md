# FPGA Whack-a-Mole with PS/2 and VGA

A SystemVerilog arcade game with a PS/2 keyboard interface and VGA output. Press **Enter** to start a round sequence, then hit the highlighted target with the corresponding **1–5** key. The display draws the target and score bar directly from pixel coordinates.

```text
PS/2 keyboard -> framed byte receiver -> make/break decoder -> game and score
                                                                    |
VGA timing counters ----------------------------------------------> renderer
```

## Source layout

- [`rtl/fpga_game_top.sv`](rtl/fpga_game_top.sv) connects the keyboard, game, and video outputs. It maps PS/2 Set 2 make and break codes to single events and ignores typematic repeats.
- [`rtl/ps2_receiver.sv`](rtl/ps2_receiver.sv) synchronizes the asynchronous clock and data, captures frames, checks odd parity and the stop bit, and recovers from incomplete frames.
- [`rtl/arcade.sv`](rtl/arcade.sv) implements the target timer, scoring, and graphics. The VGA timing uses an 800 × 525 raster with a 640 × 480 active area.

## Run the testbenches

With Icarus Verilog and GNU Make on PATH:

```sh
make test
```

The tests require no external vectors, image files, or vendor IP.

| Bench | Checks |
| --- | --- |
| [`arcade_tb`](tb/arcade_tb.sv) | Scoring, missed hits, timeout, restart, and horizontal and vertical VGA timing across a complete frame |
| [`fpga_game_top_tb`](tb/fpga_game_top_tb.sv) | Serialized PS/2 frames through the top level, parity and stop-bit rejection, timeout recovery, make and break, held-key repeats, scoring, and restart |

Direct commands for a shell with Icarus Verilog:

```sh
iverilog -g2012 -s arcade_tb -o arcade.vvp rtl/arcade.sv tb/arcade_tb.sv
vvp arcade.vvp
iverilog -g2012 -s fpga_game_top_tb -o top.vvp rtl/arcade.sv rtl/ps2_receiver.sv rtl/fpga_game_top.sv tb/fpga_game_top_tb.sv
vvp top.vvp
```

## FPGA integration

Use `fpga_game_top` as the top module. Supply a **25.175 MHz** pixel clock, a synchronous active-high reset, and a PS/2 keyboard that supplies Set 2 scan codes. Map the RGB and sync outputs using the target board's VGA interface and assign pins for that board. The RTL exposes `active`, `target`, and `score` for debug or optional external display logic. Defaults give fifteen one-second target intervals. Board-specific integration and timing closure depend on the FPGA and pinout.

## Project background

The original two-person academic project drove VGA and a seven-segment score display on an FPGA. This portable release implements the gameplay and keyboard-to-video path with procedural graphics, plus new self-checking tests. The released revision has been validated in simulation.
