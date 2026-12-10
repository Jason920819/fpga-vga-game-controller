`timescale 1ns / 1ps
module score_recoder(clk, rst, done, score, last_score, highest_score);
input clk, rst, done;
input [15:0]score;                          //score from "min add score.v"
output reg [15:0]last_score, highest_score;         

reg [15:0]last_score_next, highest_score_next;

// refresh the value of "last_score"  when one game is finish
always@*
	last_score_next = done? score : last_score;
always@(posedge clk or negedge rst)
	if (~rst)
		last_score <= 16'd0;
	else
		last_score <= last_score_next;
// decide whether refresh the value of "higest score"
always@*
    if(last_score > highest_score)
        highest_score_next = last_score;
    else 
        highest_score_next = highest_score;
always@(posedge clk or negedge rst)
	if (~rst)
		highest_score <= 16'd0;
	else
		highest_score <= highest_score_next;
		
endmodule
