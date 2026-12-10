IVERILOG ?= iverilog
VVP ?= vvp
RTL := rtl/arcade.sv rtl/ps2_receiver.sv rtl/fpga_game_top.sv

.PHONY: test
test: build/arcade.vvp build/top.vvp
	$(VVP) build/arcade.vvp
	$(VVP) build/top.vvp

build/arcade.vvp: rtl/arcade.sv tb/arcade_tb.sv
	mkdir -p build
	$(IVERILOG) -g2012 -s arcade_tb -o $@ $^

build/top.vvp: $(RTL) tb/fpga_game_top_tb.sv
	mkdir -p build
	$(IVERILOG) -g2012 -s fpga_game_top_tb -o $@ $^
