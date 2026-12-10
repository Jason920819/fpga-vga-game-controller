`timescale 1ns / 1ps
module f_ssd_div #(
    parameter [16:0] SCAN_LIMIT = 17'd65535
)(input wire clk, rst, output reg [1:0] ssd_ctl);
    reg [16:0] q;
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            q <= 0;
            ssd_ctl <= 0;
        end else if (q == SCAN_LIMIT) begin
            q <= 0;
            ssd_ctl <= ssd_ctl+1'b1;
        end else q <= q+1'b1;
    end
endmodule
