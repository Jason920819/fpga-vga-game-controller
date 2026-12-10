// Receive eleven-bit PS/2 frames in the pixel clock domain.
module ps2_receiver #(
    parameter integer TIMEOUT_CYCLES = 25175
)(
    input  logic clk, rst, ps2_clk, ps2_data,
    output logic [7:0] data,
    output logic valid,
    output logic frame_error
);
    localparam integer TIMEOUT_WIDTH = $clog2(TIMEOUT_CYCLES + 1);
    localparam logic [TIMEOUT_WIDTH-1:0] TIMEOUT_LIMIT = TIMEOUT_WIDTH'(TIMEOUT_CYCLES - 1);

    (* ASYNC_REG = "TRUE" *) logic [1:0] clock_sync, data_sync;
    logic previous_clk;
    logic [3:0] bit_index;
    logic [7:0] payload;
    logic parity, parity_ok;
    logic [TIMEOUT_WIDTH-1:0] timeout_count;
    wire falling_edge = previous_clk && !clock_sync[1];

    always_ff @(posedge clk) begin
        if (rst) begin
            clock_sync <= '1;
            data_sync <= '1;
            previous_clk <= 1;
        end else begin
            clock_sync <= {clock_sync[0], ps2_clk};
            data_sync <= {data_sync[0], ps2_data};
            previous_clk <= clock_sync[1];
        end
    end

    always_ff @(posedge clk) begin
        valid <= 0;
        frame_error <= 0;
        if (rst) begin
            bit_index <= 0;
            payload <= 0;
            data <= 0;
            parity <= 0;
            parity_ok <= 0;
            timeout_count <= 0;
        end else if (falling_edge) begin
            timeout_count <= 0;
            case (bit_index)
                0: if (!data_sync[1]) begin
                    bit_index <= 1;
                    parity <= 0;
                end
                9: begin
                    parity_ok <= parity ^ data_sync[1];
                    bit_index <= 10;
                end
                10: begin
                    if (parity_ok && data_sync[1]) begin
                        data <= payload;
                        valid <= 1;
                    end else frame_error <= 1;
                    bit_index <= 0;
                end
                default: begin
                    payload[bit_index-1] <= data_sync[1];
                    parity <= parity ^ data_sync[1];
                    bit_index <= bit_index+1'b1;
                end
            endcase
        end else if (bit_index != 0) begin
            if (timeout_count == TIMEOUT_LIMIT) begin
                bit_index <= 0;
                timeout_count <= 0;
                frame_error <= 1;
            end else timeout_count <= timeout_count+1'b1;
        end
    end
endmodule
