module fpga_game_top #(
    parameter integer ROUND_EVENTS = 15,
    parameter integer PIXEL_CLOCKS_PER_EVENT = 25_175_000,
    parameter integer PS2_TIMEOUT_CYCLES = 25_175
)(
    input  logic pixel_clk, rst, ps2_clk, ps2_data,
    output logic hsync, vsync,
    output logic [3:0] red, green, blue,
    output logic active,
    output logic [2:0] target,
    output logic [7:0] score
);
    logic [7:0] scan_code;
    logic scan_valid, frame_error;
    logic extended, release_pending;
    logic [2:0] pause_bytes, key, choice;
    logic [5:0] pressed;
    logic start, hit;

    ps2_receiver #(.TIMEOUT_CYCLES(PS2_TIMEOUT_CYCLES)) keyboard (
        .clk(pixel_clk), .rst(rst), .ps2_clk(ps2_clk), .ps2_data(ps2_data),
        .data(scan_code), .valid(scan_valid), .frame_error(frame_error)
    );

    always_comb begin
        case (scan_code)
            8'h16: key = 0;
            8'h1e: key = 1;
            8'h26: key = 2;
            8'h25: key = 3;
            8'h2e: key = 4;
            8'h5a: key = 5;
            default: key = 7;
        endcase
    end

    always_ff @(posedge pixel_clk) begin
        start <= 0;
        hit <= 0;
        if (rst) begin
            extended <= 0;
            release_pending <= 0;
            pause_bytes <= 0;
            choice <= 0;
            pressed <= 0;
        end else if (frame_error) begin
            extended <= 0;
            release_pending <= 0;
            pause_bytes <= 0;
            pressed <= 0;
        end else if (scan_valid) begin
            if (pause_bytes != 0) pause_bytes <= pause_bytes-1'b1;
            else case (scan_code)
                8'he1: pause_bytes <= 7;
                8'he0: extended <= 1;
                8'hf0: release_pending <= 1;
                default: begin
                    if (!extended && key < 6) begin
                        if (release_pending) pressed[key] <= 0;
                        else if (!pressed[key]) begin
                            pressed[key] <= 1;
                            if (key == 5) start <= 1;
                            else begin
                                choice <= key;
                                hit <= 1;
                            end
                        end
                    end
                    extended <= 0;
                    release_pending <= 0;
                end
            endcase
        end
    end

    arcade #(.ROUND_EVENTS(ROUND_EVENTS), .PIXEL_CLOCKS_PER_EVENT(PIXEL_CLOCKS_PER_EVENT)) game (
        .pixel_clk(pixel_clk), .rst(rst), .start(start), .hit(hit), .choice(choice),
        .hsync(hsync), .vsync(vsync), .red(red), .green(green), .blue(blue),
        .active(active), .target(target), .score(score)
    );
endmodule
