`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2022/06/01 23:58:34
// Design Name: 
// Module Name: vga_display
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

module vga_display #(
   parameter [25:0] SLOW_LIMIT = 26'd50000000,
   parameter [25:0] FAST_LIMIT = 26'd30000000,
   parameter [4:0] ROUND_COUNT = 5'd20,
   parameter [16:0] SCORE_SCAN_LIMIT = 17'd65535
) (
   inout PS2_DATA,
   inout PS2_CLK,
   input role,
   input speed,
   input clk,
   input rst,
   input show_last,
   output [3:0] vgaRed,
   output [3:0] vgaGreen,
   output [3:0] vgaBlue,
   output hsync,
   output vsync,
   output [3:0]ssd_en,
   output [7:0]ssd_led,
   output [15:0] LED
    );
    wire [511:0]key_down;
    wire [8:0]last_change;
    wire key_valid;
    wire [11:0] data;
    wire clk_25MHz;
    wire clk_22;
    wire [16:0] pixel_addr;
    wire [11:0] pixel;
    wire valid;
    wire [9:0] h_cnt; //640
    wire [9:0] v_cnt;  //480
    wire [2:0] state;
    wire speed_mode;
    wire [1:0] RS;
    wire backspace_pul;
    wire enter_pul;
    wire [9:1] num_pul;
    wire f_speed;
    wire gameover;
    wire press_valid;
    wire hole_num;
    wire start, main, done, show_game_score;
    wire [15:0] score, last_score, highest_score;
    wire [5:1]  hole;
    wire [5:1]hole_mod;
    wire [1:0] ssd_ctl;
    
    assign start = (state == 3'b001);
    assign main = (state == 3'b000);
    assign done = (state == 3'b011);
    assign show_game_score = start|done;
    

    clock_divisor clk_wiz_0_inst(
      .clk(clk),
      .rst(rst),
      .clk1(clk_25MHz),
      .clk22(clk_22)
    );
  
    vga_controller   vga_inst(
      .pclk(clk_25MHz),
      .reset(rst),
      .hsync(hsync),
      .vsync(vsync),
      .valid(valid),
      .h_cnt(h_cnt),
      .v_cnt(v_cnt)
    );
    KeyboardDecoder U0(
    .key_down(key_down),
    .last_change(last_change),
    .key_valid(key_valid),
    .PS2_DATA(PS2_DATA),
    .PS2_CLK(PS2_CLK),
    .rst(rst),
    .clk(clk)
    );
    
    fsm U_fsm(
    .state(state),
    .RS(RS),
    .enter_pul(enter_pul), 
    .num_pul(num_pul), 
    .backspace_pul(backspace_pul),
    .clk(clk),
    .rst(~rst),
    .role(role),
    .speed(speed),
    .gameover(gameover)
    );
   pixel_gen U_pixel(
   .RS(RS),
   .h_cnt(h_cnt),
   .v_cnt(v_cnt),
   .state(state),
   .valid(valid),
   .hole(hole),
   .clk(clk_25MHz),
   .vgaRed(vgaRed),
   .vgaGreen(vgaGreen),
   .vgaBlue(vgaBlue)
   );
   pulse_keyboard U_pulse_keyboard(
   .clk(clk), 
   .rst(~rst), 
   .key_down(key_down), 
   .enter_pul(enter_pul), 
   .num_pul(num_pul), 
   .backspace_pul(backspace_pul)
   );
   speed_ctl #(
   .SLOW_LIMIT(SLOW_LIMIT), .FAST_LIMIT(FAST_LIMIT), .ROUND_COUNT(ROUND_COUNT)
   ) U_speed(
   .RS(RS),
   .clk(clk), 
   .rst(~rst),
   .en(start),
   .f_speed(f_speed), 
   .press_valid(press_valid), 
   .gameover(gameover)
   );
   random U_random(
   .clk(f_speed), 
   .rst(~rst), 
   .hole(hole));
   
   min_add_score U_min(
   .clk(clk), 
   .rst(~rst), 
   .press_valid(press_valid), 
   .start(start), 
   .main(main), 
   .hole(hole), 
   .num_pul(num_pul), 
   .hole_mod(hole_mod), 
   .score(score)
   ); 
   f_ssd_div #(.SCAN_LIMIT(SCORE_SCAN_LIMIT)) U_f_ssd(.clk(clk), .rst(~rst), .ssd_ctl(ssd_ctl));

   score_recoder U_score_recoder(.clk(clk), .rst(~rst), .done(done), .score(score), 
							.last_score(last_score), .highest_score(highest_score));

SSD_display U_SSD_display(.ssd_ctl(ssd_ctl), .last_score(last_score), .show_last(show_last), .show_game_score(show_game_score), 
						.highest_score(highest_score), .score(score), .ssd_led(ssd_led), .ssd_en(ssd_en), .rst(~rst));
	LED U_led(
    .clk(clk), .rst(~rst), .done(done), .LED(LED)
    );					 
						
  
endmodule

