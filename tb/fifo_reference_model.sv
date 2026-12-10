`timescale 1ns/1ps

module fifo_reference_model (
    input  logic                        clk,
    input  logic                        rst_n,
    input  fifo_tb_pkg::fifo_request_t  request,
    output fifo_tb_pkg::fifo_response_t expected
);
    localparam int DEPTH = 8;
    logic [7:0] words[$:DEPTH-1];

    always @(posedge clk) begin
        if (!rst_n) begin
            words.delete();
            expected.data_out <= '0;
        end else begin
            int size_before;
            size_before = words.size();
            if (request.rd_en && size_before > 0)
                expected.data_out <= words.pop_front();
            if (request.wr_en && size_before < DEPTH)
                words.push_back(request.data_in);
        end

        expected.empty <= (words.size() == 0);
        expected.full  <= (words.size() == DEPTH);
    end
endmodule
