`timescale 1ns/1ps

module fifo_coverage (
    input logic                           clk,
    input fifo_tb_pkg::fifo_observation_t observed
);
    localparam logic [1:0] IDLE = 2'b00, READ = 2'b01, WRITE = 2'b10, BOTH = 2'b11;
    localparam logic [1:0] PARTIAL = 2'b00, EMPTY = 2'b01, FULL = 2'b10;
    wire [1:0] command = {observed.request.wr_en, observed.request.rd_en};
    wire [1:0] flags_before = {observed.full_before, observed.empty_before};
    wire [1:0] flags_after = {observed.response.full, observed.response.empty};

    logic [3:0] level;
    logic previous_rst_n, previous_idle;
    logic [7:0] previous_data_in;

    typedef enum {OTHER, PUSH, POP, FULL_WRITE, EMPTY_READ, PARTIAL_RESET} event_t;
    event_t activity;
    always_comb begin
        activity = OTHER;
        if (observed.rst_n) begin
            case (command)
                WRITE: activity = observed.full_before  ? FULL_WRITE : PUSH;
                READ:  activity = observed.empty_before ? EMPTY_READ : POP;
                default: activity = OTHER;
            endcase
        end else if (!observed.rst_n && flags_before == PARTIAL) begin
            activity = PARTIAL_RESET;
        end
    end

    covergroup fifo_cg;
        option.per_instance = 1;

        write_depth: coverpoint level iff (observed.rst_n && command == WRITE) {
            bins accepted[] = {[0:7]};
            bins attempted_when_full = {8};
        }
        read_depth: coverpoint level iff (observed.rst_n && command == READ) {
            bins attempted_when_empty = {0};
            bins accepted[] = {[1:8]};
        }
        simultaneous_depth: coverpoint level iff (observed.rst_n && command == BOTH) {
            bins empty_fifo = {0};
            bins partial_fifo[] = {[1:7]};
            bins full_fifo = {8};
        }

        flag_changes: coverpoint {command, flags_before, flags_after} iff (observed.rst_n) {
            bins first_write  = {{WRITE, EMPTY, PARTIAL}};
            bins eighth_write = {{WRITE, PARTIAL, FULL}};
            bins first_read_from_full = {{READ, FULL, PARTIAL}};
            bins last_read    = {{READ, PARTIAL, EMPTY}};
            bins rejected_write = {{WRITE, FULL, FULL}};
            bins rejected_read  = {{READ, EMPTY, EMPTY}};
            bins simultaneous_partial = {{BOTH, PARTIAL, PARTIAL}};
            bins simultaneous_keeps_full = {{BOTH, FULL, FULL}};
        }
        empty_bypass: coverpoint (observed.response.data_out == observed.request.data_in)
                iff (observed.rst_n && command == BOTH && flags_before == EMPTY && flags_after == EMPTY) {
            bins forwarded = {1};
        }
        one_word_exchange: coverpoint (observed.response.data_out != observed.request.data_in)
                iff (observed.rst_n && command == BOTH && level == 1 && flags_after == PARTIAL) {
            bins different_words = {1};
        }

        idle_depth: coverpoint level iff (observed.rst_n && command == IDLE && previous_idle &&
                observed.request.data_in != previous_data_in && flags_after == flags_before) {
            bins empty_fifo = {0};
            bins half_full = {4};
            bins full_fifo = {8};
        }
        
        partial_reset: coverpoint command iff (!observed.rst_n && flags_before == PARTIAL && flags_after == EMPTY) {
            bins idle = {IDLE};
            bins writing = {WRITE};
            bins reading = {READ};
            bins simultaneous = {BOTH};
        }

        sequences: coverpoint activity iff (observed.rst_n || previous_rst_n) {
            bins consecutive_reads = (POP => POP);
            bins write_then_read = (PUSH => POP);
            bins read_then_write = (POP => PUSH);
            bins two_fill_drain_rounds = (PUSH[*8] => POP[*8] => PUSH[*8] => POP[*8]);
            bins drain_after_rejected_write = (FULL_WRITE => POP[*8]);
            bins recover_after_empty_read = (EMPTY_READ => PUSH => POP);
            bins recover_after_reset = (PARTIAL_RESET => PUSH => POP);
        }
    endgroup

    fifo_cg coverage = new();

    always @(negedge clk) begin
        coverage.sample();
        previous_rst_n = observed.rst_n;
        previous_idle = observed.rst_n && command == IDLE;
        previous_data_in = observed.request.data_in;

        if (!observed.rst_n || flags_after == EMPTY) level = 0;
        else if (flags_after == FULL)                level = 8;
        else if (flags_before == EMPTY)              level = 1;
        else if (flags_before == FULL)               level = 7;
        else if (command == WRITE)                   level = level + 1'b1;
        else if (command == READ)                    level = level - 1'b1;
    end
endmodule
