`timescale 1ns/1ps

module fifo_tb;
    import fifo_tb_pkg::*;

    bit clk;
    bit rst_n;
    logic wr_en, rd_en;
    logic [7:0] data_in, data_out;
    logic full, empty;

    fifo_request_t     request;
    fifo_response_t    expected;
    fifo_observation_t observed;

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1'b1;
    end

    fifo_generator generator (
        .clk     (clk),
        .rst_n   (rst_n),
        .request (request)
    );

    fifo_driver driver (
        .request (request),
        .wr_en   (wr_en),
        .rd_en   (rd_en),
        .data_in (data_in)
    );

    fifo dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .wr_en    (wr_en),
        .rd_en    (rd_en),
        .data_in  (data_in),
        .data_out (data_out),
        .full     (full),
        .empty    (empty)
    );

    fifo_reference_model reference_model (
        .clk      (clk),
        .rst_n    (rst_n),
        .request  (request),
        .expected (expected)
    );

    fifo_monitor monitor (
        .clk      (clk),
        .rst_n    (rst_n),
        .wr_en    (wr_en),
        .rd_en    (rd_en),
        .data_in  (data_in),
        .data_out (data_out),
        .full     (full),
        .empty    (empty),
        .observed (observed)
    );

    fifo_scoreboard scoreboard (
        .clk      (clk),
        .expected (expected),
        .observed (observed)
    );

    fifo_coverage coverage_collector (
        .clk      (clk),
        .observed (observed)
    );

    task automatic apply_reset(input int unsigned cycles = 1,
                               input fifo_request_t during_reset = '0);
        if (cycles == 0) return;
        wait (rst_n);
        if (clk) @(negedge clk);
        rst_n = 1'b0;
        generator.drive_request(during_reset, cycles);
        rst_n = 1'b1;
    endtask
endmodule
