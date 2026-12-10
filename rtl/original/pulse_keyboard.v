`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2022/06/04 10:18:49
// Design Name: 
// Module Name: pulse_keyboard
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

module pulse_keyboard(clk, rst, key_down, enter_pul, num_pul, backspace_pul);
input clk, rst;
input [511:0]key_down;
output enter_pul, backspace_pul;
output [9:1]num_pul;


one_pulse key_1(.in_debounce(key_down[8'h69]), .clk(clk), .rst(rst), .pulse(num_pul[1])); 
one_pulse key_2(.in_debounce(key_down[8'h72]), .clk(clk), .rst(rst), .pulse(num_pul[2])); 
one_pulse key_3(.in_debounce(key_down[8'h7A]), .clk(clk), .rst(rst), .pulse(num_pul[3])); 
one_pulse key_4(.in_debounce(key_down[8'h6B]), .clk(clk), .rst(rst), .pulse(num_pul[4])); 
one_pulse key_5(.in_debounce(key_down[8'h73]), .clk(clk), .rst(rst), .pulse(num_pul[5])); 
one_pulse key_6(.in_debounce(key_down[8'h74]), .clk(clk), .rst(rst), .pulse(num_pul[6])); 
one_pulse key_7(.in_debounce(key_down[8'h6C]), .clk(clk), .rst(rst), .pulse(num_pul[7])); 
one_pulse key_8(.in_debounce(key_down[8'h75]), .clk(clk), .rst(rst), .pulse(num_pul[8])); 
one_pulse key_9(.in_debounce(key_down[8'h7D]), .clk(clk), .rst(rst), .pulse(num_pul[9])); 
one_pulse enter(.in_debounce(key_down[8'h5A]), .clk(clk), .rst(rst), .pulse(enter_pul)); 
one_pulse backspace(.in_debounce(key_down[8'h66]), .clk(clk), .rst(rst), .pulse(backspace_pul)); 
endmodule

