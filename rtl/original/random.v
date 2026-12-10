`timescale 1ns / 1ps

module random(clk, rst, hole);
input clk;            // use the "f_speed" from the output of "spped_ctl.v"
input rst;
output reg [4:0]hole;

/////////////////////////generate a  random number 7 bits number q
reg [6:0]q, d;
always@*
begin
	d[6:1] = q[5:0];
	d[0] = q[5]^q[4]^q[3]^q[0];
end
always@(posedge clk or negedge rst)
	if (~rst)
		q = 7'b1111111;
	else
		q = d;
		
///////////////////////////////// which hole appear a mole
always@*
		begin
			case(q[3:0])
				4'd0: hole = 5'b00001;
				4'd1: hole = 5'b00010;
				4'd2: hole = 5'b00100;
				4'd3: hole = 5'b01000;
				4'd4: hole = 5'b10000;
				4'd5: hole = 5'b00001;
				4'd6: hole = 5'b00010;
				4'd7: hole = 5'b00100;
				4'd8: hole = 5'b00100;
				4'd9: hole = 5'b01000;
				4'd10: hole = 5'b01000;
				4'd11: hole = 5'b01000;
				4'd12: hole = 5'b10000;
				4'd13: hole = 5'b10000;
				4'd14: hole = 5'b00001;
				4'd15: hole = 5'b00010;
				default: hole = 5'b00000;
			endcase
		end
		
endmodule