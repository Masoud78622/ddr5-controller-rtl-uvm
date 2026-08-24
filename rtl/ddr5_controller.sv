module ddr5_controller (

    input  logic        clk,
    input  logic        rst,

    // =========================================================
    // USER INTERFACE
    // =========================================================

    input  logic        req_valid,
    input  logic        req_write,
    input  logic [31:0] req_addr,
    input  logic [255:0] req_wdata,

    output logic [255:0] req_rdata,
    output logic        req_ready,
    output logic        req_done,


    // =========================================================
    // DRAM-SIDE INTERFACE
    // =========================================================

    output logic [1:0]  dram_bank_group,
    output logic [1:0]  dram_bank,
    output logic [15:0] dram_row,
    output logic [9:0]  dram_column,

    output logic [2:0]  dram_cmd,

    output logic [255:0] dram_wdata,
    input  logic [255:0] dram_rdata
);


    // =========================================================
    // ADDRESS MAP
    // =========================================================

    logic [1:0]  bank_group;
    logic [1:0]  bank;
    logic [15:0] row;
    logic [9:0]  column;


    ddr5_address_map u_address_map (

        .address    (req_addr),

        .bank_group (bank_group),
        .bank       (bank),
        .row        (row),
        .column     (column)

    );


    // =========================================================
    // BANK MANAGER
    // =========================================================

    logic        bank_row_open;
    logic [15:0] bank_open_row;

    logic        bank_activate;
    logic        bank_precharge;


    ddr5_bank_manager u_bank_manager (

        .clk        (clk),
        .rst        (rst),

        .bank_group (bank_group),
        .bank       (bank),

        .activate   (bank_activate),
        .precharge  (bank_precharge),

        .row_addr   (row),

        .row_open   (bank_row_open),
        .open_row   (bank_open_row)

    );


    // =========================================================
    // REFRESH
    // =========================================================

    logic refresh_request;
    logic refresh_done;


    ddr5_refresh u_refresh (

        .clk              (clk),
        .rst              (rst),

        .refresh_request  (refresh_request),
        .refresh_done     (refresh_done)

    );


    // =========================================================
    // TIMING
    // =========================================================

    logic timing_activate;
    logic timing_read;
    logic timing_write;
    logic timing_precharge;
    logic timing_refresh;

    logic activate_ready;
    logic read_ready;
    logic write_ready;
    logic precharge_ready;
    logic refresh_ready;


    ddr5_timing u_timing (

        .clk              (clk),
        .rst              (rst),

        .start_activate   (timing_activate),
        .start_read       (timing_read),
        .start_write      (timing_write),
        .start_precharge  (timing_precharge),
        .start_refresh    (timing_refresh),

        .activate_ready   (activate_ready),
        .read_ready       (read_ready),
        .write_ready      (write_ready),
        .precharge_ready  (precharge_ready),
        .refresh_ready    (refresh_ready)

    );


    // =========================================================
    // SCHEDULER
    // =========================================================

    logic scheduler_activate;
    logic scheduler_read;
    logic scheduler_write;
    logic scheduler_precharge;

    logic scheduler_refresh_done;
    logic scheduler_request_done;


    ddr5_scheduler u_scheduler (

        .clk                  (clk),
        .rst                  (rst),

        .request_valid        (req_valid),
        .request_write        (req_write),

        .request_bank_group   (bank_group),
        .request_bank         (bank),

        .request_row         (row),

        .row_open             (bank_row_open),
        .open_row             (bank_open_row),

        .activate_ready       (activate_ready),
        .read_ready           (read_ready),
        .write_ready          (write_ready),
        .precharge_ready      (precharge_ready),

        .refresh_request      (refresh_request),

        .do_activate          (scheduler_activate),
        .do_read              (scheduler_read),
        .do_write             (scheduler_write),
        .do_precharge         (scheduler_precharge),

        .refresh_done         (scheduler_refresh_done),
        .request_done         (scheduler_request_done)

    );


    // =========================================================
    // COMMAND GENERATOR
    // =========================================================

    logic command_valid;


    ddr5_command u_command (

        .clk                  (clk),
        .rst                  (rst),

        .request_activate     (scheduler_activate),
        .request_read         (scheduler_read),
        .request_write        (scheduler_write),
        .request_precharge    (scheduler_precharge),
        .request_refresh      (scheduler_refresh_done),

        .activate_ready       (activate_ready),
        .read_ready           (read_ready),
        .write_ready          (write_ready),
        .precharge_ready      (precharge_ready),
        .refresh_ready        (refresh_ready),

        .dram_cmd             (dram_cmd),
        .command_valid        (command_valid)

    );


    // =========================================================
    // COMMAND → BANK / TIMING CONTROL
    // =========================================================

    always_comb begin

        bank_activate  = 1'b0;
        bank_precharge = 1'b0;

        timing_activate  = 1'b0;
        timing_read      = 1'b0;
        timing_write     = 1'b0;
        timing_precharge = 1'b0;
        timing_refresh   = 1'b0;

        if (command_valid) begin

            case (dram_cmd)

                3'b001: begin
                    bank_activate   = 1'b1;
                    timing_activate = 1'b1;
                end

                3'b010: begin
                    timing_read = 1'b1;
                end

                3'b011: begin
                    timing_write = 1'b1;
                end

                3'b100: begin
                    bank_precharge  = 1'b1;
                    timing_precharge = 1'b1;
                end

                3'b101: begin
                    timing_refresh = 1'b1;
                end

                default: begin
                end

            endcase

        end

    end


    // =========================================================
    // READ / WRITE DATA PATH
    // =========================================================

    logic [255:0] dram_write_data;
    logic [255:0] read_data;

    logic read_enable;
    logic write_enable;
    logic data_valid;


    ddr5_read_write u_read_write (

        .clk              (clk),
        .rst              (rst),

        .request_valid    (req_valid),
        .request_write    (req_write),

        .write_data       (req_wdata),

        .dram_read_data   (dram_rdata),

        .dram_write_data  (dram_write_data),

        .read_enable      (read_enable),
        .write_enable     (write_enable),

        .read_data        (read_data),
        .data_valid       (data_valid)

    );


    // =========================================================
    // BURST ENGINE
    // =========================================================

    logic burst_start;
    logic burst_write;

    logic [63:0] burst_write_beat;
    logic [63:0] burst_read_beat;

    logic [63:0] burst_read_data;

    logic burst_active;
    logic burst_done;

    logic [3:0] beat_count;


    assign burst_start = scheduler_read | scheduler_write;

    assign burst_write = scheduler_write;


    ddr5_burst u_burst (

        .clk          (clk),
        .rst          (rst),

        .burst_start  (burst_start),
        .burst_write  (burst_write),

        .write_data   (dram_write_data[63:0]),
        .write_beat   (burst_write_beat),

        .read_beat    (burst_read_beat),
        .read_data    (burst_read_data),

        .burst_active (burst_active),
        .burst_done   (burst_done),

        .beat_count   (beat_count)

    );


    // =========================================================
    // ARBITER
    // =========================================================

    logic [3:0] request_vector;

    logic       grant_valid;
    logic [1:0] grant_index;


    assign request_vector = {
        1'b0,
        refresh_request,
        req_write,
        req_valid & ~req_write
    };


    ddr5_arbiter u_arbiter (

        .clk           (clk),
        .rst           (rst),

        .request_valid (request_vector),

        .grant_valid   (grant_valid),
        .grant_index   (grant_index),

        .request_done  (scheduler_request_done)

    );


    // =========================================================
    // USER INTERFACE OUTPUTS
    // =========================================================

    always_comb begin

        req_ready = (grant_valid && grant_index == 2'd0);

        req_done  = scheduler_request_done;

        req_rdata = '0;

        if (data_valid)
            req_rdata = {{192{1'b0}}, read_data};

    end


    // =========================================================
    // DRAM OUTPUTS
    // =========================================================

    assign dram_bank_group = bank_group;
    assign dram_bank       = bank;
    assign dram_row        = row;
    assign dram_column     = column;

    assign dram_wdata      = {{192{1'b0}}, burst_write_beat};

endmodule