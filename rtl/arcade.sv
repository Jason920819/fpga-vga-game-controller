// Pixel-clock domain. Start and hit inputs are synchronous one-cycle events.
module arcade #(
    parameter integer ROUND_EVENTS = 15,
    parameter integer PIXEL_CLOCKS_PER_EVENT = 25_175_000
)(
    input logic pixel_clk, rst, start, hit,
    input logic [2:0] choice,
    output logic hsync, vsync,
    output logic [3:0] red, green, blue,
    output logic active,
    output logic [2:0] target,
    output logic [7:0] score
);
    integer px, py, divider, rounds;
    integer origin_x;
    logic [7:0] lfsr;
    logic ended;
    always_ff @(posedge pixel_clk) begin
        if (rst) begin
            px<=0; py<=0; divider<=0; rounds<=0;
            lfsr<=8'h89; target<=0; score<=0; active<=0; ended<=0;
        end else begin
            if (px == 799) begin
                px<=0;
                py <= (py == 524) ? 0 : py+1;
            end else px<=px+1;

            if (!active && start) begin
                active<=1; ended<=0; score<=0; divider<=0; rounds<=0;
                target<=lfsr%5;
            end else if (active) begin
                if (hit && choice == target && score != 255)
                    score<=score+1;
                if (divider == PIXEL_CLOCKS_PER_EVENT-1) begin
                    divider<=0;
                    lfsr<={lfsr[6:0],lfsr[7]^lfsr[5]^lfsr[4]^lfsr[3]};
                    target<=lfsr[6:0]%5;
                    if (rounds == ROUND_EVENTS-1) begin
                        active<=0; ended<=1;
                    end else rounds<=rounds+1;
                end else divider<=divider+1;
            end
        end
    end
    assign hsync = !(px>=656 && px<752);
    assign vsync = !(py>=490 && py<492);
    assign origin_x=64+104*int'(target);

    always_comb begin
        red=0; green=0; blue=0;
        if (px<640 && py<480) begin
            blue=active ? 3 : 5;
            if (active && px>=origin_x && px<origin_x+76 && py>=198 && py<274) begin
                red=15; green=8; blue=0;
            end
            if (py>=24 && py<38 && px>=24 && px<24+int'(score)*2)
                green=15;
            if (ended && py>=360 && py<370)
                red=12;
        end
    end
endmodule

