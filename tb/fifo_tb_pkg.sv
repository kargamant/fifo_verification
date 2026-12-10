`timescale 1ns/1ps

package fifo_tb_pkg;
    typedef struct packed {
        logic       wr_en;
        logic       rd_en;
        logic [7:0] data_in;
    } fifo_request_t;

    typedef struct packed {
        logic [7:0] data_out;
        logic       full;
        logic       empty;
    } fifo_response_t;

    typedef struct packed {
        logic           rst_n;
        fifo_request_t  request;
        logic           full_before;
        logic           empty_before;
        fifo_response_t response;
    } fifo_observation_t;
endpackage
