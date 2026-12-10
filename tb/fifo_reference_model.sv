`timescale 1ns/1ps

module fifo_reference_model (
    input  logic                        clk,
    input  logic                        rst_n,
    input  fifo_tb_pkg::fifo_request_t  request,
    output fifo_tb_pkg::fifo_response_t expected
);
    // TODO: update the reference queue and predict the post-edge response.
endmodule
