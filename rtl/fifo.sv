`timescale 1ns/1ps

module fifo (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       wr_en,
    input  logic [7:0] data_in,
    input  logic       rd_en,
    output logic [7:0] data_out,
    output logic       full,
    output logic       empty
);
    logic [7:0] mem [0:7];
    logic [2:0] wr_ptr, rd_ptr;
    logic [3:0] count;
    logic       wr_fire, rd_fire;

    assign full  = (count == 4'd8);
    assign empty = (count == 4'd0);

    // Both requests use the flags from before the active clock edge.
    assign wr_fire = rst_n && wr_en && !full;
    assign rd_fire = rst_n && rd_en && !empty;

    always_ff @(posedge clk) begin
        if (wr_fire)
            mem[wr_ptr] <= data_in;
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr   <= '0;
            rd_ptr   <= '0;
            count    <= '0;
            data_out <= '0;
        end else begin
            if (wr_fire)
                wr_ptr <= wr_ptr + 1'b1;

            if (rd_fire) begin
                data_out <= mem[rd_ptr];
                rd_ptr   <= rd_ptr + 1'b1;
            end

            case ({wr_fire, rd_fire})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: ; // Both or neither accepted: occupancy is unchanged.
            endcase
        end
    end
endmodule
