`timescale 1ns/1ps

module fifo_generator (
    input  logic                       clk,
    input  logic                       rst_n,
    output fifo_tb_pkg::fifo_request_t request
);
    initial begin
        request = '0;
        // TODO: issue requests before the sampling edge.
    end
endmodule
