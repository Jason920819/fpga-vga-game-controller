`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2022/06/04 22:17:42
// Design Name: 
// Module Name: counter_x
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
module counterx(clk, rst, en, q, updw, borrow, carry);
input clk, rst, en, updw;
output [3:0]q;
output borrow, carry;

reg [3:0]q, q_next;
reg [3:0]addend;
wire jump;
wire [1:0]mux_sel;

assign borrow = (~updw) & (q == 4'd0);
assign carry = updw & (q == 4'd9);
assign jump = borrow | carry;         // borrow or carry happens              
assign mux_sel = {en & jump, en & (carry|(~jump))};

always@*
    if(updw == 1)
        addend = 4'b0001;           // score +1
    else
        addend = 4'b1111;           // score -1
always@*
	case(mux_sel)
		2'b00: q_next = q;
		2'b01: q_next = q + addend;
		2'b10: q_next = 4'd9;
		2'b11: q_next = 4'd0;
	endcase

always@(posedge clk or negedge rst)
begin
    if (~rst)
        q <= 4'b0000;
    else
        q <= q_next;
end

endmodule
