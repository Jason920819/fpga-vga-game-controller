`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2022/06/04 10:34:39
// Design Name: 
// Module Name: one_pulse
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

`timescale 1ns / 1ps
module one_pulse(
  clk,  // clock input
  rst, //active low reset
  in_debounce, // input trigger
  pulse // output one pulse 
);

// Declare I/Os
input clk;  // clock input
input rst; //active low reset
input in_debounce; // input trigger
output reg pulse; // output one pulse 


// Declare internal nodes
reg in_trig_delay;
reg out_pulse_next;
// Buffer input 
always @(posedge clk or negedge rst)
  if (~rst)
    in_trig_delay <= 1'b0; 
  else
    in_trig_delay <= in_debounce;

// Pulse generation
always@* out_pulse_next = in_debounce & (~in_trig_delay);

always @(posedge clk or negedge rst)
  if (~rst)
    pulse <=1'b0;
  else
    pulse <= out_pulse_next;

endmodule

