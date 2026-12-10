`timescale 1ns/1ps

module fifo_driver (
    input  fifo_tb_pkg::fifo_request_t request,
    output logic                       wr_en,
    output logic                       rd_en,
    output logic [7:0]                 data_in
);
    assign wr_en   = request.wr_en;
    assign rd_en   = request.rd_en;
    assign data_in = request.data_in;
endmodule
