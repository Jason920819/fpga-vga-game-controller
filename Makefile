IVERILOG ?= iverilog
VVP ?= vvp
PYTHON ?= python3
RTL := rtl/arcade.sv rtl/ps2_receiver.sv rtl/fpga_game_top.sv
ORIGINAL_RTL := $(wildcard rtl/original/*.v) rtl/asset_roms.v rtl/ps2_receiver.sv

.PHONY: assets test test-original test-portable
assets:
	$(PYTHON) scripts/generate_assets.py

test: test-original test-portable

test-original: assets build/original.vvp
	$(VVP) build/original.vvp

test-portable: build/arcade.vvp build/top.vvp
	$(VVP) build/arcade.vvp
	$(VVP) build/top.vvp

build/original.vvp: $(ORIGINAL_RTL) tb/original_game_tb.sv
	mkdir -p build
	$(IVERILOG) -g2012 -s original_game_tb -o $@ $^

build/arcade.vvp: rtl/arcade.sv tb/arcade_tb.sv
	mkdir -p build
	$(IVERILOG) -g2012 -s arcade_tb -o $@ $^

build/top.vvp: $(RTL) tb/fpga_game_top_tb.sv
	mkdir -p build
	$(IVERILOG) -g2012 -s fpga_game_top_tb -o $@ $^
