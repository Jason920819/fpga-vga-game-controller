`timescale 1ns / 1ps
module original_game_tb;
    localparam [2:0] MENU=0, GAME=1, SETTINGS=2, GAMEOVER=3;
    logic clk=0, rst=1, role=0, speed=0, show_last=0;
    logic keyboard_clock=1, keyboard_data=1;
    tri PS2_CLK, PS2_DATA;
    wire [3:0] vgaRed,vgaGreen,vgaBlue,ssd_en;
    wire [7:0] ssd_led;
    wire hsync,vsync;
    wire [15:0] LED;
    logic [9:0] check_x=160,check_y=140;
    logic [2:0] check_state=MENU;
    logic [1:0] check_selection=0;
    logic [4:0] check_hole=0;
    logic check_valid=1;
    wire [11:0] check_rgb;
    logic [7:0] chosen_key;

    assign PS2_CLK=keyboard_clock;
    assign PS2_DATA=keyboard_data;
    always #5 clk=!clk;
    vga_display #(.SLOW_LIMIT(2500),.FAST_LIMIT(1500),.ROUND_COUNT(3),
                  .SCORE_SCAN_LIMIT(9)) dut (.*);
    pixel_gen renderer(.clk(clk),.h_cnt(check_x),.v_cnt(check_y),.state(check_state),
        .RS(check_selection),.valid(check_valid),.hole(check_hole),
        .vgaRed(check_rgb[11:8]),.vgaGreen(check_rgb[7:4]),.vgaBlue(check_rgb[3:0]));

    task automatic bit_frame(input logic value);
        keyboard_data=value;
        repeat(5) @(negedge clk);
        keyboard_clock=0;
        repeat(5) @(negedge clk);
        keyboard_clock=1;
        repeat(5) @(negedge clk);
    endtask

    task automatic code(input logic [7:0] scan);
        bit_frame(0);
        for (int i=0;i<8;i++) bit_frame(scan[i]);
        bit_frame(~^scan);
        bit_frame(1);
        repeat(10) @(negedge clk);
    endtask

    task automatic tap(input logic [7:0] scan);
        code(scan);
        code(8'hf0);
        code(scan);
    endtask

    task automatic state_is(input logic [2:0] expected);
        int wait_cycles;
        wait_cycles=0;
        while (dut.state !== expected && wait_cycles < 25000) begin
            @(negedge clk);
            wait_cycles++;
        end
        if (dut.state !== expected)
            $fatal(1,"Expected menu state %d; got %d",expected,dut.state);
        repeat(4) @(negedge clk);
    endtask

    task automatic expect_unit_digit(input logic [7:0] segments);
        int wait_cycles;
        wait_cycles=0;
        @(negedge clk);
        while (ssd_en !== 4'b1110 && wait_cycles<50) begin
            @(negedge clk);
            wait_cycles++;
        end
        if (ssd_en !== 4'b1110 || ssd_led !== segments)
            $fatal(1,"Score display mismatch: enables=%b segments=%b",ssd_en,ssd_led);
    endtask

    task automatic pixel_is(input logic [11:0] color);
        repeat (4) @(negedge clk);
        if (check_rgb !== color)
            $fatal(1,"VGA artwork mismatch: expected %h got %h",color,check_rgb);
    endtask

    initial begin
        #1 rst=0;
        #1 rst=1;
        repeat(5) @(negedge clk);
        rst=0;
        state_is(MENU);
        pixel_is(12'h126);
        tap(8'h72);
        state_is(SETTINGS);
        role=1; speed=1;
        repeat(4) @(negedge clk);
        if (dut.RS !== 2'b11 || dut.U_speed.speed_num !== 1500)
            $fatal(1,"Character or fast difficulty selection was not latched");
        check_state=SETTINGS;
        pixel_is(12'h214);
        tap(8'h66);
        state_is(MENU);
        role=0; speed=0;
        if (dut.RS !== 2'b11) $fatal(1,"Settings were not retained outside menu");

        check_state=GAME;
        pixel_is(12'h352);
        check_x=194;check_y=185;check_hole=5'b00100;
        check_selection=2'b00;
        pixel_is(12'hd68);
        check_selection=2'b10;
        pixel_is(12'hf90);
        check_valid=0;
        pixel_is(0);
        check_valid=1;check_state=GAMEOVER;
        check_x=160;check_y=140;
        pixel_is(12'h416);

        tap(8'h69);
        state_is(GAME);
        case (dut.hole)
            5'b00001: chosen_key=8'h72;
            5'b00010: chosen_key=8'h7a;
            5'b00100: chosen_key=8'h6b;
            5'b01000: chosen_key=8'h73;
            5'b10000: chosen_key=8'h74;
            default: $fatal(1,"No active target: %b",dut.hole);
        endcase
        tap(chosen_key);
        if (dut.score !== 16'h0001) $fatal(1,"Keyboard hit did not increment score");
        expect_unit_digit(8'b1001_1111);
        state_is(GAMEOVER);
        if (LED !== 16'hffff || dut.highest_score !== 1 || dut.last_score !== 1)
            $fatal(1,"Game-over score capture failed");
        tap(8'h5a);
        state_is(MENU);

        tap(8'h72);
        state_is(SETTINGS);
        if (dut.RS !== 0 || dut.U_speed.speed_num !== 2500)
            $fatal(1,"Slow difficulty selection failed");
        tap(8'h66);
        state_is(MENU);
        tap(8'h69);
        state_is(GAME);
        state_is(GAMEOVER);
        if (dut.highest_score !== 1 || dut.last_score !== 0)
            $fatal(1,"Last score and high score were not retained independently");
        tap(8'h5a);
        state_is(MENU);
        show_last=0;
        expect_unit_digit(8'b1001_1111);
        show_last=1;
        expect_unit_digit(8'b0000_0011);
        $display("PASS original game: PS/2, all screens and settings, RGB sprites, game-over, last/high score and seven-segment scan");
        $finish;
    end

    initial begin
        #800000;
        $fatal(1,"Original game test timed out");
    end
endmodule
