`timescale 1ns / 1ps

`define N0 8'b0000_0011
`define N1 8'b1001_1111
`define N2 8'b0010_0101
`define N3 8'b0000_1101
`define N4 8'b1001_1001
`define N5 8'b0100_1001
`define N6 8'b0100_0001
`define N7 8'b0001_1111
`define N8 8'b0000_0001
`define N9 8'b0000_1001
`define DEFAULT 8'b1111_1111

module SSD_display(ssd_ctl, show_game_score, last_score, show_last, highest_score, score, ssd_led, ssd_en, rst);
					
input rst, show_last, show_game_score;
input [1:0]ssd_ctl;
input [15:0]last_score, highest_score, score;
output reg[7:0]ssd_led;
output [3:0]ssd_en;
reg [3:0]value;

assign ssd_en[0] = ~(ssd_ctl == 2'b00)|(~rst);
assign ssd_en[1] = ~(ssd_ctl == 2'b01)|(~rst);
assign ssd_en[2] = ~(ssd_ctl == 2'b10)|(~rst);
assign ssd_en[3] = ~(ssd_ctl == 2'b11)|(~rst);

always@*
    case({show_game_score, show_last, ssd_ctl})
        4'b0111:  value <= last_score[15:12];
        4'b0110:  value <= last_score[11:8];
        4'b0101:  value <= last_score[7:4];
        4'b0100:  value <= last_score[3:0];
        4'b0011:  value <= highest_score[15:12];
        4'b0010:  value <= highest_score[11:8];
        4'b0001:  value <= highest_score[7:4];
        4'b0000:  value <= highest_score[3:0];
        4'b1011:  value <= score[15:12];
        4'b1010:  value <= score[11:8];
        4'b1001:  value <= score[7:4];
        4'b1000:  value <= score[3:0];
        4'b1111:  value <= score[15:12];
        4'b1110:  value <= score[11:8];
        4'b1101:  value <= score[7:4];
        4'b1100:  value <= score[3:0];
		default: value <= 4'd0;
    endcase

always@*
    case(value)
     4'd0:  ssd_led = `N0;
     4'd1:  ssd_led = `N1;
     4'd2:  ssd_led = `N2;
     4'd3:  ssd_led = `N3;
     4'd4:  ssd_led = `N4;
     4'd5:  ssd_led = `N5;
     4'd6:  ssd_led = `N6;
     4'd7:  ssd_led = `N7;
     4'd8:  ssd_led = `N8;
     4'd9:  ssd_led = `N9;
    default:ssd_led = `DEFAULT;
endcase
endmodule