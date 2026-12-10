`timescale 1ns/1ps

module fifo_scoreboard (
    input logic                           clk,
    input fifo_tb_pkg::fifo_response_t    expected,
    input fifo_tb_pkg::fifo_observation_t observed
);
    always @(negedge clk) begin
        if (observed.response !== expected) begin
            $fatal(1, "FIFO mismatch at %0t: rst_n=%b wr_en=%b rd_en=%b data_in=%h; expected data_out=%h full=%b empty=%b; observed data_out=%h full=%b empty=%b",
                   $time, observed.rst_n, observed.request.wr_en,
                   observed.request.rd_en, observed.request.data_in,
                   expected.data_out, expected.full, expected.empty,
                   observed.response.data_out, observed.response.full, observed.response.empty);
        end
    end
endmodule
