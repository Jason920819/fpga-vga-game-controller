`timescale 1ns / 1ps
module counter_4digit(count_clk, updw, count_en, rst, value);
                       
input count_clk, rst;
input updw;                 // is it +1 or -1
input count_en;             // +1 or -1 is going to happen
output [15:0]value;         // 4digits score
wire [3:0]en, br, ca;
wire lock;

assign lock = ~(updw?(ca[0] & ca[1] & ca[2] & ca[3]):(br[0] & br[1] & br[2] & br[3]));
assign en[0] = count_en & lock;
assign en[1] = en[0] & (updw?ca[0] : br[0]);
assign en[2] = en[1] & (updw?ca[1] : br[1]);
assign en[3] = en[2] & (updw?ca[2] : br[2]);


counterx Digit0(.clk(count_clk), .rst(rst), .en(en[0]), .q(value[3:0]), .borrow(br[0]), .carry(ca[0]), .updw(updw) );
counterx Digit1(.clk(count_clk), .rst(rst), .en(en[1]), .q(value[7:4]), .borrow(br[1]), .carry(ca[1]), .updw(updw) );
counterx Digit2(.clk(count_clk), .rst(rst), .en(en[2]), .q(value[11:8]), .borrow(br[2]), .carry(ca[2]), .updw(updw) );
counterx Digit3(.clk(count_clk), .rst(rst), .en(en[3]), .q(value[15:12]), .borrow(br[3]), .carry(ca[3]), .updw(updw) );

endmodule
