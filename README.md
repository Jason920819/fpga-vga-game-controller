# FPGA Whack-a-Mole with PS/2, VGA, and Score History

The original academic game's architecture, restored with portable RTL dependencies. The PS/2 keypad controls the start screen, settings menu, five-hole game, and game-over screen. The board switches select the character and difficulty. The seven-segment display shows the current score, the last completed score, or the high score.

## Controls

| Input | Action |
| --- | --- |
| Keypad 1 | Start a game from the menu |
| Keypad 2 | Open the settings screen from the menu |
| Role and speed switches | Select the pig or penguin and slow or fast mode in settings |
| Backspace | Return to the menu |
| Keypad 4, 5, 6 and 2, 3 | Hit the top-row and bottom-row targets, respectively |
| Enter | Return to the menu after the game ends |
| Show-last switch | Select last score or high score in the menu |

## Run the tests

From the repo root, with Python 3, Icarus Verilog and GNU Make:

```sh
make test
```

[`original_game_tb.sv`](tb/original_game_tb.sv) sends real PS/2 frames, exercises the state machine and role/speed settings, checks both sprite colors and all four screen assets, scores a hit, plays a second game, and checks the last/high score and active-low seven-segment outputs. Use `make test-original` for this test alone. The previous compact demo is also available via `make test-portable`; its tests cover full-frame VGA timing plus PS/2 frame errors and typematic behavior.

On PowerShell with Icarus on PATH:

```powershell
python scripts/generate_assets.py
$rtl = @(Get-ChildItem rtl/original -Filter '*.v' | ForEach-Object FullName)
iverilog -g2012 -s original_game_tb -o build/original.vvp @rtl rtl/asset_roms.v rtl/ps2_receiver.sv tb/original_game_tb.sv
if ($LASTEXITCODE -eq 0) { vvp build/original.vvp }
```

## RTL and assets

- [`rtl/original/`](rtl/original/) keeps the 21 source filenames from the original design and the `vga_display` top-level interface. It includes the menu state machine, target generator, BCD scoring, historical score registers, display multiplexer, and VGA pixel path.
- [`scripts/generate_assets.py`](scripts/generate_assets.py) creates four original 180 × 120 RGB444 screens and two original 90 × 60 sprites under `build/assets/`. [`rtl/asset_roms.v`](rtl/asset_roms.v) supplies the six synchronous ROM interfaces expected by the game's pixel generator.
- [`rtl/fpga_game_top.sv`](rtl/fpga_game_top.sv) is the previous compact, procedural-graphics demo.

The released build uses an independently written receive-only PS/2 adapter in `Ps2Interface.v` and adjusts the keyboard controller to accept Set 2 input without issuing device commands. The archived PS/2 implementation carried a third-party notice and is excluded. Other integration changes cover reset and simulation timing parameters, a deterministic score/display scan, and pixel bounds and blanking. The game follows the original screen flow, controls, and hardware scoring.

## Board integration

Generate the ROM images from the repo root before synthesis. Use `vga_display` as the top and include `rtl/original/*.v`, `rtl/asset_roms.v`, and `rtl/ps2_receiver.sv`. The original clock divider derives a nominal 25 MHz pixel clock from a 100 MHz input. Assign the board's own VGA, PS/2, switch, LED, and seven-segment pins and IO standards. The restored version was verified in simulation. Board constraints and timing sign-off are target-specific.

This release is based on a two-person academic project and preserves the team's game structure with newly generated assets.
