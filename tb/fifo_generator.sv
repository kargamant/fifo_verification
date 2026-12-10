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

    function automatic fifo_tb_pkg::fifo_request_t make_request(
        input logic wr_en, rd_en,
        input logic [7:0] data_in = '0
    );
        return '{wr_en: wr_en, rd_en: rd_en, data_in: data_in};
    endfunction

    function automatic fifo_tb_pkg::fifo_request_t random_read_or_write(
        input logic full, empty
    );
        logic wr_en;
        if (empty)     wr_en = 1'b1;
        else if (full) wr_en = 1'b0;
        else           wr_en = 1'($urandom_range(1, 0));
        return make_request(wr_en, !wr_en, 8'($urandom));
    endfunction

    task automatic drive_request(
        input fifo_tb_pkg::fifo_request_t item,
        input int unsigned cycles = 1
    );
        if (cycles == 0) return;
        if (clk) @(negedge clk);
        request <= item;
        repeat (cycles) @(posedge clk);
        @(negedge clk);
        request <= '0;
    endtask

    task automatic write_word(input logic [7:0] data);
        drive_request(make_request(1'b1, 1'b0, data));
    endtask

    task automatic read_words(input int unsigned count = 1);
        drive_request(make_request(1'b0, 1'b1), count);
    endtask

    task automatic read_write_word(input logic [7:0] data);
        drive_request(make_request(1'b1, 1'b1, data));
    endtask

    task automatic idle_cycles(input int unsigned count = 1, input logic [7:0] data_in = '0);
        drive_request(make_request(1'b0, 1'b0, data_in), count);
    endtask

    task automatic write_burst(input int unsigned count, input logic [7:0] first_data = '0);
        for (int unsigned i = 0; i < count; i++)
            write_word(first_data + 8'(i));
    endtask
endmodule
