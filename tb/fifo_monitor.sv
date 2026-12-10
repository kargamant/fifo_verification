`timescale 1ns/1ps

module fifo_monitor (
    input  logic                           clk,
    input  logic                           rst_n,
    input  logic                           wr_en,
    input  logic                           rd_en,
    input  logic [7:0]                     data_in,
    input  logic [7:0]                     data_out,
    input  logic                           full,
    input  logic                           empty,
    output fifo_tb_pkg::fifo_observation_t observed
);
    // TODO: capture the request and flags entering the rising edge.
    // Sample the response after the DUT registers have updated.
endmodule
