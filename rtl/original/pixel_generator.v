`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2022/06/02 16:00:38
// Design Name: 
// Module Name: pixel_generator
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module pixel_gen(
   input [9:0] h_cnt,
   input [9:0] v_cnt,
   input [2:0] state,
   input [1:0] RS,
   input valid,
   input clk,
   input [4:0] hole,
   output reg [3:0] vgaRed,
   output reg [3:0] vgaGreen,
   output reg [3:0] vgaBlue
   );
   wire [12:0] role_addr;
   wire [11:0] data;
   wire [11:0] start_pixel, over_pixel;
   wire [11:0] menu_pixel, pork_pixel;
   wire [11:0] game_pixel, penguin_pixel;
   wire [14:0] pixel_addr;
   reg [7:0] position;
   wire [9:0]move_x, move_y;
   wire main_pos_x, main_pos_y;
   wire [9:0]h_cnt_move, v_cnt_move;
   wire [3:0] mode_R, mode_G, mode_B;
   wire [9:0] h_cnt_hole, v_cnt_hole;
   reg [9:0] position_x, position_y;
   
    assign pixel_addr = (h_cnt_move>>1)+(180*((v_cnt_move)>>1));
    assign h_cnt_move = h_cnt - move_x;
    assign v_cnt_move = v_cnt - move_y;
    assign move_x = main_pos_x & main_pos_y ? 140 : h_cnt;
    assign move_y = main_pos_x & main_pos_y? 120: v_cnt;
    assign main_pos_x = h_cnt >= 140 & h_cnt <= 499;
    assign main_pos_y = v_cnt >= 120 & v_cnt <= 359;
    
    assign mode_R = h_cnt % 15;
    assign mode_G = v_cnt % 15;
    assign mode_B = pixel_addr % 15;

    assign role_addr = (h_cnt_hole) + 90* (v_cnt_hole);
    assign h_cnt_hole = h_cnt - position_x;
    assign v_cnt_hole = v_cnt - position_y;

    blk_mem_gen_0 blk_mem_start_inst(
          .clka(clk),
          .wea(1'b0),
          .addra(pixel_addr),
          .dina(12'd0),
          .douta(start_pixel)
        ); 
    blk_mem_gen_1 blk_mem_gen_menu_inst(
          .clka(clk),
          .wea(1'b0),
          .addra(pixel_addr),
          .dina(12'd0),
          .douta(menu_pixel)
        ); 
    blk_mem_gen_game blk_mem_gen_game_inst(
          .clka(clk),
          .wea(1'b0),
          .addra(pixel_addr),
          .dina(12'd0),
          .douta(game_pixel)
        ); 
    blk_mem_gen_pork blk_mem_gen_pork_inst(
          .clka(clk),
          .wea(1'b0),
          .addra(role_addr),
          .dina(12'd0),
          .douta(pork_pixel)
        ); 
    blk_mem_gen_penguin blk_mem_gen_penguin_inst(
          .clka(clk),
          .wea(1'b0),
          .addra(role_addr),
          .dina(12'd0),
          .douta(penguin_pixel)
        ); 
        blk_mem_gen_2 blk_mem_gameover_inst(
          .clka(clk),
          .wea(1'b0),
          .addra(pixel_addr),
          .dina(12'd0),
          .douta(over_pixel)
        ); 
always@* begin
     position_x = h_cnt;
     position_y = v_cnt;
     if (!valid)
        {vgaRed, vgaGreen, vgaBlue} = 12'd0;
     else if (state ==  3'b000)
        {vgaRed, vgaGreen, vgaBlue} = (h_cnt >= 140 && h_cnt <= 499 && v_cnt >= 120 && v_cnt <= 359) ? start_pixel:12'h0;
     else if (state == 3'b010)
        begin
        if (RS == 2'b00) 
        {vgaRed, vgaGreen, vgaBlue} = ((h_cnt >= 310 && h_cnt <= 373 && v_cnt >= 230 && v_cnt <= 240) || (h_cnt >= 310 && h_cnt <= 373 && v_cnt >= 329 && v_cnt <= 339)) ? 
        {mode_R, mode_G, mode_B} : ((main_pos_x && main_pos_y) ? menu_pixel : 12'd0);
        else if (RS == 2'b10) 
        {vgaRed, vgaGreen, vgaBlue} = ((h_cnt >= 402 && h_cnt <= 465 && v_cnt >= 230 && v_cnt <= 240) || (h_cnt >= 310 && h_cnt <= 373 && v_cnt >= 329 && v_cnt <= 339)) ? 
        {mode_R, mode_G, mode_B} : ((main_pos_x && main_pos_y) ? menu_pixel : 12'd0);
        else if (RS == 2'b01) 
        {vgaRed, vgaGreen, vgaBlue} = ((h_cnt >= 310 && h_cnt <= 373 && v_cnt >= 230 && v_cnt <= 240) || (h_cnt >= 402 && h_cnt <= 465 && v_cnt >= 329 && v_cnt <= 339)) ? 
        {mode_R, mode_G, mode_B} : ((main_pos_x && main_pos_y) ? menu_pixel : 12'd0);
        else if (RS == 2'b11) 
        {vgaRed, vgaGreen, vgaBlue} = ((h_cnt >= 402 && h_cnt <= 465 && v_cnt >= 230 && v_cnt <= 240) || (h_cnt >= 402 && h_cnt <= 465 && v_cnt >= 329 && v_cnt <= 339)) ? 
        {mode_R, mode_G, mode_B} : ((main_pos_x && main_pos_y) ? menu_pixel : 12'd0);
        else
        {vgaRed, vgaGreen, vgaBlue} = (h_cnt >= 140 && h_cnt <= 499 && v_cnt >= 120 && v_cnt <= 359) ? menu_pixel:12'h0;
        end
     else if (state == 3'b001) // game 
        begin
        if (hole[2] && RS[1] == 1 &&  h_cnt >= 150 && h_cnt < 240 && v_cnt >= 150 && v_cnt <= 208)
             begin 
             position_x = 150;
             position_y = 150;
            {vgaRed, vgaGreen, vgaBlue} = (penguin_pixel != 12'hFFF) ? penguin_pixel:game_pixel; 
            end
        else  if (hole[2] && RS[1] == 0 && h_cnt >= 150 && h_cnt < 240 && v_cnt >= 150 && v_cnt <= 208)
            begin 
             position_x = 150;
             position_y = 150;
            {vgaRed, vgaGreen, vgaBlue} = (pork_pixel != 12'hFFF) ? pork_pixel:game_pixel; 
            end
        else if (hole[3] && RS[1] == 1 && h_cnt >= 270 && h_cnt < 360 && v_cnt >= 150 && v_cnt <= 208)
             begin 
             position_x = 270;
             position_y = 150;
            {vgaRed, vgaGreen, vgaBlue} =  (penguin_pixel != 12'hFFF) ? penguin_pixel:game_pixel;
            end 
        else  if (hole[3] && RS[1] == 0  && h_cnt >= 270 && h_cnt < 360 && v_cnt >= 150 && v_cnt <= 208)
             begin 
             position_x = 270;
             position_y = 150;
            {vgaRed, vgaGreen, vgaBlue} = (pork_pixel != 12'hFFF) ? pork_pixel:game_pixel; 
            end
        else if (hole[4] && RS[1] == 1 && h_cnt >= 400 && h_cnt < 490 && v_cnt >= 150 && v_cnt <= 208)
             begin 
             position_x = 400;
             position_y = 150;
            {vgaRed, vgaGreen, vgaBlue} = (penguin_pixel != 12'hFFF) ? penguin_pixel:game_pixel;
            end 
        else  if (hole[4] && RS[1] == 0 && h_cnt >= 400 && h_cnt < 490 && v_cnt >= 150 && v_cnt <= 208)
             begin 
             position_x = 400;
             position_y = 150;
            {vgaRed, vgaGreen, vgaBlue} = (pork_pixel != 12'hFFF) ? pork_pixel:game_pixel; 
            end
        else if (hole[0] && RS[1] == 1 && h_cnt >= 205 && h_cnt <= 294 && v_cnt >= 250 && v_cnt <= 308)
             begin 
             position_x = 205;
             position_y = 250;
            {vgaRed, vgaGreen, vgaBlue} = (penguin_pixel != 12'hFFF) ? penguin_pixel:game_pixel;
            end 
        else  if (hole[0] && RS[1] == 0 && h_cnt >= 205 && h_cnt <= 294 && v_cnt >= 250 && v_cnt <= 308)
            begin 
             position_x = 205;
             position_y = 250;
            {vgaRed, vgaGreen, vgaBlue} = (pork_pixel != 12'hFFF) ? pork_pixel:game_pixel; 
            end
        else if (hole[1] && RS[1] == 1 && h_cnt >= 340 && h_cnt < 430 && v_cnt >= 250 && v_cnt <= 308)
             begin 
             position_x = 340;
             position_y = 250;
            {vgaRed, vgaGreen, vgaBlue} = (penguin_pixel != 12'hFFF) ? penguin_pixel:game_pixel; 
            end
        else  if (hole[1] && RS[1] == 0 && h_cnt >= 340 && h_cnt < 430 && v_cnt >= 250 && v_cnt <= 308)
             begin 
             position_x = 340;
             position_y = 250;
            {vgaRed, vgaGreen, vgaBlue} = (pork_pixel != 12'hFFF) ? pork_pixel:game_pixel;
            end
        else
            begin 
             position_x = h_cnt;
             position_y = v_cnt; 
            {vgaRed, vgaGreen, vgaBlue} = (h_cnt >= 140 && h_cnt <= 499 && v_cnt >= 120 && v_cnt <= 359) ? game_pixel:12'h0; 
            end
        end
     else if (state ==  3'b011)
        {vgaRed, vgaGreen, vgaBlue} = (h_cnt >= 140 && h_cnt <= 499 && v_cnt >= 120 && v_cnt <= 359) ? over_pixel:12'h0;    
     else 
        {vgaRed, vgaGreen, vgaBlue} = 12'd0;
end
endmodule


