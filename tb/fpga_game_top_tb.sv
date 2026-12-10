module fpga_game_top_tb;
    logic pixel_clk=0, rst=1, ps2_clk=1, ps2_data=1;
    logic hsync, vsync, active;
    logic [3:0] red, green, blue;
    logic [2:0] target;
    logic [7:0] score, target_code, miss_code;

    fpga_game_top #(
        .ROUND_EVENTS(2), .PIXEL_CLOCKS_PER_EVENT(4096), .PS2_TIMEOUT_CYCLES(48)
    ) dut (.*);
    always #5 pixel_clk = !pixel_clk;

    task automatic serial_bit(input bit value);
        ps2_data = value;
        repeat (5) @(negedge pixel_clk);
        ps2_clk = 0;
        repeat (5) @(negedge pixel_clk);
        ps2_clk = 1;
        repeat (5) @(negedge pixel_clk);
    endtask

    task automatic frame(input logic [7:0] code,
                         input bit corrupt_parity, corrupt_stop);
        serial_bit(0);
        for (int i=0;i<8;i++) serial_bit(code[i]);
        serial_bit((~(^code)) ^ corrupt_parity);
        serial_bit(!corrupt_stop);
        ps2_data = 1;
        repeat (5) @(negedge pixel_clk);
    endtask

    function automatic logic [7:0] scan_for(input logic [2:0] zone);
        case(zone)
            0: return 8'h16;
            1: return 8'h1e;
            2: return 8'h26;
            3: return 8'h25;
            4: return 8'h2e;
            default: return 0;
        endcase
    endfunction

    initial begin
        repeat(3) @(negedge pixel_clk);
        rst=0;
        frame(8'h5a,1,0);
        if (active !== 0) $fatal(1,"Bad parity started a game");
        frame(8'h5a,0,1);
        if (active !== 0) $fatal(1,"Bad stop bit started a game");
        serial_bit(0);
        repeat(64) @(negedge pixel_clk);
        frame(8'h5a,0,0);
        if (!active || target>4 || score!==0) $fatal(1,"Valid Enter did not start a game");

        target_code=scan_for(target);
        miss_code=scan_for(3'((int'(target)+1)%5));
        frame(miss_code,0,0);
        if (score!==0) $fatal(1,"Incorrect target scored");
        frame(8'he0,0,0);
        frame(target_code,0,0);
        if (score!==0) $fatal(1,"Extended key scored");
        frame(target_code,0,0);
        if (score!==1) $fatal(1,"Correct key did not score");
        frame(target_code,0,0);
        if (score!==1) $fatal(1,"Typematic repeat produced a second hit");
        frame(8'hf0,0,0);
        frame(target_code,0,0);
        if (score!==1) $fatal(1,"Break sequence scored");
        frame(target_code,0,0);
        if (score!==2) $fatal(1,"Key was not rearmed after release");

        frame(8'hf0,0,0);
        frame(8'h5a,0,0);
        repeat(8250) @(negedge pixel_clk);
        if (active !== 0 || score!==2) $fatal(1,"Game did not expire cleanly");
        frame(8'h5a,0,0);
        if (!active || score!==0) $fatal(1,"Game restart failed");
        $display("PASS PS/2 and game: parity, stop, timeout, hit, miss, release, repeat and restart");
        $finish;
    end
endmodule
