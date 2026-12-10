`timescale 1ns / 1ps
// Preserve the game decoder's make/break interface using receive-only PS/2.
module KeyboardCtrl_0 #(
    parameter integer SYSCLK_FREQUENCY_HZ = 100000000
)(
    output reg [7:0] key_in,
    output reg is_extend, is_break, valid,
    output wire err,
    input wire PS2_DATA, PS2_CLK, rst, clk
);
    wire [7:0] rx_data;
    wire rx_valid;
    reg pending_break, pending_extend;

    Ps2Interface #(.SYSCLK_FREQUENCY_HZ(SYSCLK_FREQUENCY_HZ)) ps2 (
        .ps2_clk(PS2_CLK), .ps2_data(PS2_DATA), .clk(clk), .rst(rst),
        .rx_data(rx_data), .rx_valid(rx_valid), .err(err)
    );

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            key_in <= 0;
            is_extend <= 0;
            is_break <= 0;
            valid <= 0;
            pending_break <= 0;
            pending_extend <= 0;
        end else begin
            valid <= 0;
            if(err) begin
                pending_break <= 0;
                pending_extend <= 0;
            end else if(rx_valid) begin
                case (rx_data)
                    8'hf0: pending_break <= 1;
                    8'he0: pending_extend <= 1;
                    8'haa: begin
                        pending_break <= 0;
                        pending_extend <= 0;
                    end
                    default: begin
                        key_in <= rx_data;
                        is_break <= pending_break;
                        is_extend <= pending_extend;
                        pending_break <= 0;
                        pending_extend <= 0;
                        valid <= 1;
                    end
                endcase
            end else begin
                is_break <= 0;
                is_extend <= 0;
            end
        end
    end
endmodule
