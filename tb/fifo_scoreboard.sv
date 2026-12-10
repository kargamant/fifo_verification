`timescale 1ns/1ps

module fifo_scoreboard (
    input logic                           clk,
    input fifo_tb_pkg::fifo_response_t    expected,
    input fifo_tb_pkg::fifo_observation_t observed
);
    // TODO: compare expected and observed results for the same clock edge.
endmodule
