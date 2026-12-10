`timescale 1ns / 1ps
`define STATE_MENU 3'b000
`define STATE_GAME 3'b001
`define STATE_SET 3'b010
`define STATE_GAMEOVER 3'b011
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
module fsm(
    output reg [2:0] state,
    output reg [1:0] RS,
    input enter_pul, 
    input [9:1] num_pul, 
    input backspace_pul,
    input role,
    input speed,
    input gameover,
    input clk,
    input rst
    );
    reg [2:0] next_state;
    reg [1:0] RS_tmp;
    
always@*
    case(state)
    `STATE_MENU: // menu
        if(num_pul[1])
            next_state = `STATE_GAME;
        else if (num_pul[2])
            next_state = `STATE_SET;
        else
            next_state = `STATE_MENU;
    `STATE_GAME: // game
        if  (gameover)
            next_state = `STATE_GAMEOVER;
        else if (backspace_pul)
            next_state = `STATE_MENU;
        else
            next_state = `STATE_GAME;
    `STATE_SET:
        if (backspace_pul)
            next_state = `STATE_MENU;
        else 
            next_state = `STATE_SET;
    `STATE_GAMEOVER:
        if (enter_pul)
            next_state = `STATE_MENU;
        else
            next_state = `STATE_GAMEOVER;
    default:
        next_state = `STATE_MENU;
    endcase
    
    always@(posedge clk or negedge rst)
    if(~rst)
        state <= `STATE_MENU;
    else
        state <= next_state;
        
// speed mode
always@*
    if(state == `STATE_SET)
        begin
        if (role == 0 && speed == 0)
            RS_tmp = 2'b00;
        else if (role == 1 && speed == 0)
            RS_tmp = 2'b10; 
        else if (role == 0 && speed == 1)
            RS_tmp = 2'b01;
        else
            RS_tmp = 2'b11;
        end
     else
        RS_tmp = RS;    
        
always@(posedge clk or negedge rst)
    if(~rst)
        RS <= 2'b00;
    else
        RS <= RS_tmp;
        
endmodule
