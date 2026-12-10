`timescale 1ns / 1ps
`define ASSET_ROM(NAME, ADDRESS_WIDTH, DEPTH, FILE_PATH) \
module NAME( \
    input wire clka, wea, input wire [ADDRESS_WIDTH-1:0] addra, \
    input wire [11:0] dina, output reg [11:0] douta \
); \
    reg [11:0] pixels [0:DEPTH-1]; \
    initial $readmemh(FILE_PATH, pixels); \
    always @(posedge clka) begin \
        if (addra < DEPTH) douta <= pixels[addra]; \
        else douta <= 12'hfff; \
    end \
endmodule

`ASSET_ROM(blk_mem_gen_0, 15, 21600, "build/assets/start.mem")
`ASSET_ROM(blk_mem_gen_1, 15, 21600, "build/assets/settings.mem")
`ASSET_ROM(blk_mem_gen_game, 15, 21600, "build/assets/game.mem")
`ASSET_ROM(blk_mem_gen_2, 15, 21600, "build/assets/gameover.mem")
`ASSET_ROM(blk_mem_gen_pork, 13, 5400, "build/assets/pig.mem")
`ASSET_ROM(blk_mem_gen_penguin, 13, 5400, "build/assets/penguin.mem")
`undef ASSET_ROM
