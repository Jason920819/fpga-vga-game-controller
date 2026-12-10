`timescale 1ns / 1ps
// Receive-only PS/2 adapter for keyboards that stream Set 2 scan codes.
module Ps2Interface #(
    parameter integer SYSCLK_FREQUENCY_HZ = 100000000
)(
    input wire ps2_clk, ps2_data, clk, rst,
    output wire [7:0] rx_data,
    output wire rx_valid, err
);
    ps2_receiver #(.TIMEOUT_CYCLES(SYSCLK_FREQUENCY_HZ / 1000)) rx (
        .clk(clk), .rst(rst), .ps2_clk(ps2_clk), .ps2_data(ps2_data),
        .data(rx_data), .valid(rx_valid), .frame_error(err)
    );
endmodule
