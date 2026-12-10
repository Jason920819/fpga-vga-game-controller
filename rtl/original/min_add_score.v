`timescale 1ns / 1ps

module min_add_score(clk, rst, press_valid, start, main, hole, num_pul, hole_mod, score);
input clk, rst, press_valid;
input start, main;
input [9:1] num_pul;
input [5:1] hole;
output reg [5:1]hole_mod;     // where are the mole right now
output [15:0]score;

reg [5:1]hole_mod_next;
reg [5:1]flag, flag_next;
reg [5:1]press_suc, press_fail;
wire flag_rst;
wire plus1, minus1;
wire score_change;
integer i, j, k;

assign score_change = plus1 | minus1;
assign flag_rst = press_valid&start;
assign plus1 = press_suc[5]|press_suc[4]|press_suc[3]|press_suc[2]|press_suc[1];
assign minus1 = press_fail[5]|press_fail[4]|press_fail[3]|press_fail[2]|press_fail[1];

///////////////////////////does what we press correspond to the mole hole
always@*
begin
	for (i = 1; i <= 5; i = i + 1) 
	begin
	press_suc[i] = (num_pul[i+1] & press_valid & hole_mod[i] & start);
	press_fail[i] = (num_pul[i+1] & press_valid & (~hole_mod[i]) & start);
	end
end

////////////////////////////////did we hit the mole, if yes, then flag == 1,turn into 0 when the next mole show up
always@*
	for (j = 1; j <= 5; j = j + 1) flag_next[j] = press_suc[j] ^ flag[j];
	
always@(posedge clk or negedge flag_rst)
	if (~flag_rst)
		flag <= 5'd0;
	else
		flag <= flag_next;
/////////////////////////////////		erase the mole that we hit, refresh where is the mole
always@*
	for (k = 1; k <= 5; k = k + 1) hole_mod_next[k] = ((~flag[k]) & hole[k] & start);
always@(posedge clk or negedge rst)
	if (~rst)
		hole_mod <= 5'd0;
	else
		hole_mod <= hole_mod_next;
/////////////////////////////////         count the score
counter_4digit U0 (.count_clk(clk), .updw(plus1&(~minus1)), .count_en(score_change), .rst(rst & (~main)), .value(score)); 

endmodule
