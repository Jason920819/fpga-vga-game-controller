`timescale 1ns / 1ps

module speed_ctl #(
    parameter [25:0] SLOW_LIMIT = 26'd50000000,
    parameter [25:0] FAST_LIMIT = 26'd30000000,
    parameter [4:0] ROUND_COUNT = 5'd20
)(RS, clk, rst, en, f_speed, press_valid, gameover);
input [1:0] RS;                           // if speed == 0, use slow mode, if speed ==1, use fast mode
input clk, rst, en;
output f_speed, press_valid, gameover;

reg [25:0]speed_num;
reg [25:0] q, d;
wire equal, time_out;
wire equal_mod;
reg f_speed, f_speed_next;
reg [4:0]times_count, times_count_next;
wire count_rst;

assign equal = (q == speed_num);              // count to speed num then == 1
assign equal_mod = (q == (speed_num - 1));    // count to speed num-1 then == 1
assign press_valid = ~((~f_speed) & equal_mod); // only = 0 when a new mole appear
assign time_out = (times_count >= ROUND_COUNT);        //whether 20 moles has shown up
assign count_rst = rst & en;

always@*
	case(RS)
		2'b00: speed_num = SLOW_LIMIT;
		2'b10: speed_num = SLOW_LIMIT;
		2'b11: speed_num = FAST_LIMIT;
		2'b01: speed_num = FAST_LIMIT;
	endcase

//////////////countung q
always@*
	d = ((en & (~equal))?(q+1) : 26'd0);
always@(posedge clk or negedge rst)
	if (~rst)
		q <= 26'd0;
	else
		q <= d;
///////////////////////////////////////////////output the speed
always@*
	f_speed_next = (~en) | (f_speed ^ equal);
always@(posedge clk or negedge rst)
	if (~rst)
		f_speed <= 1'b1;
	else
		f_speed <= f_speed_next;
///////////////////////////////////////////////count how many mole show up
always@*
	times_count_next = (~time_out) & en? times_count + 1 : 5'd0;
always@(posedge f_speed or negedge count_rst)
	if (~count_rst)
		times_count <= 5'd0;
	else
		times_count <= times_count_next;
///////////////////////////////////////////////deliver a gameover signal when 20 moles shown up
one_pulse game_complete(.in_debounce(~time_out), .clk(clk), .rst(rst), .pulse(gameover)); 
endmodule