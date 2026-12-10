module arcade_tb;
    logic pixel_clk=0, rst=1, start=0, hit=0, hsync, vsync, active;
    logic [2:0] choice=0, target;
    logic [3:0] red, green, blue;
    logic [7:0] score;
    arcade #(.ROUND_EVENTS(2),.PIXEL_CLOCKS_PER_EVENT(16)) dut (.*);
    always #5 pixel_clk=!pixel_clk;
    initial begin
        repeat (2) @(negedge pixel_clk);
        rst=0; start=1;
        @(negedge pixel_clk);
        start=0;
        if (!active || score !== 0 || target>=5) $fatal(1,"Game did not start");
        choice=target; hit=1;
        @(negedge pixel_clk);
        choice=(target+1)%5;
        if (score !== 1) $fatal(1,"Hit not scored");
        @(negedge pixel_clk);
        hit=0;
        if (score !== 1) $fatal(1,"Miss scored");
        repeat (34) @(negedge pixel_clk);
        if (active) $fatal(1,"Game timer did not expire");
        start=1;
        @(negedge pixel_clk);
        start=0;
        if (!active || score!==0) $fatal(1,"Restart failed");
        while (dut.px != 656) @(negedge pixel_clk);
        if (hsync !== 0 || vsync !== 1 || {red,green,blue} !== 0)
            $fatal(1,"Bad horizontal sync or blanking");
        repeat (96) @(negedge pixel_clk);
        if (hsync !== 1) $fatal(1,"Wrong sync pulse width");
        repeat (800*490-752) @(negedge pixel_clk);
        if (vsync !== 0 || {red,green,blue} !== 0)
            $fatal(1,"Bad vertical sync or blanking");
        repeat (800*2) @(negedge pixel_clk);
        if (vsync !== 1) $fatal(1,"Wrong vertical sync pulse width");
        repeat (800*(525-492)) @(negedge pixel_clk);
        if (dut.px !== 0 || dut.py !== 0 || {red,green,blue} !== 12'h005)
            $fatal(1,"Raster did not wrap to the first active pixel");
        $display("PASS FPGA game: scoring, timer, restart, VGA line and frame timing");
        $finish;
    end

    initial begin
        #4_300_000;
        $fatal(1,"VGA test did not reach the end of a frame");
    end
endmodule

