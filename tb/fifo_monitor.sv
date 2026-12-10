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
    always @(posedge clk) begin
        fifo_tb_pkg::fifo_observation_t sample;

        sample.rst_n        = rst_n;
        sample.request      = '{wr_en: wr_en, rd_en: rd_en, data_in: data_in};
        sample.full_before  = full;
        sample.empty_before = empty;

        #1ps;
        sample.response = '{data_out: data_out, full: full, empty: empty};
        observed = sample;
    end
endmodule
