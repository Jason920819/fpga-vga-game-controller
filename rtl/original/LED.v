`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2022/06/05 13:20:18
// Design Name: 
// Module Name: LED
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


module LED(
    input clk,
    input rst,
    input done,
    output reg [15:0] LED
    );
    reg [15:0] LED_tmp;
 always @*   
 if (done)
    LED_tmp = 16'b1111_1111_1111_1111;
 else 
    LED_tmp = 16'b0;
 always@(posedge clk or negedge rst)
    if (~rst)
        LED <= 16'b0;
    else
        LED <= LED_tmp; 
endmodule
