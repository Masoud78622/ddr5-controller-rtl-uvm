module ddr5_scheduler (

    input  logic        clk,
    input  logic        rst,

    input  logic        request_valid,
    input  logic        request_write,

    input  logic [1:0]  request_bank_group,
    input  logic [1:0]  request_bank,
    input  logic [15:0] request_row,

    input  logic        row_open,
    input  logic [15:0] open_row,

    input  logic        activate_ready,
    input  logic        read_ready,
    input  logic        write_ready,
    input  logic        precharge_ready,

    input  logic        refresh_request,

    output logic        do_activate,
    output logic        do_read,
    output logic        do_write,
    output logic        do_precharge,

    output logic        refresh_done,
    output logic        request_done
);

    typedef enum logic [2:0] {
        S_IDLE,
        S_ACTIVATE,
        S_ACCESS,
        S_PRECHARGE,
        S_REFRESH
    } scheduler_state_t;

    scheduler_state_t state, next_state;


    // =========================================================
    // State register
    // =========================================================

    always_ff @(posedge clk) begin

        if (rst)
            state <= S_IDLE;

        else
            state <= next_state;

    end


    // =========================================================
    // Next-state logic
    // =========================================================

    always_comb begin

        next_state = state;

        case (state)

            S_IDLE: begin

                if (refresh_request)
                    next_state = S_REFRESH;

                else if (request_valid) begin

                    if (!row_open)
                        next_state = S_ACTIVATE;

                    else if (open_row == request_row)
                        next_state = S_ACCESS;

                    else
                        next_state = S_PRECHARGE;

                end

            end


            S_ACTIVATE: begin

                if (activate_ready)
                    next_state = S_ACCESS;

            end


            S_ACCESS: begin

                if ((request_write && write_ready) ||
                    (!request_write && read_ready))

                    next_state = S_IDLE;

            end


            S_PRECHARGE: begin

                if (precharge_ready)
                    next_state = S_ACTIVATE;

            end


            S_REFRESH: begin

                next_state = S_IDLE;

            end


            default: begin

                next_state = S_IDLE;

            end

        endcase

    end


    // =========================================================
    // Output logic
    // =========================================================

    always_comb begin

        do_activate  = 1'b0;
        do_read      = 1'b0;
        do_write     = 1'b0;
        do_precharge = 1'b0;

        refresh_done = 1'b0;
        request_done = 1'b0;


        case (state)

            S_ACTIVATE: begin

                if (activate_ready)
                    do_activate = 1'b1;

            end


            S_ACCESS: begin

                if (request_write) begin

                    if (write_ready)
                        do_write = 1'b1;

                end

                else begin

                    if (read_ready)
                        do_read = 1'b1;

                end

            end


            S_PRECHARGE: begin

                if (precharge_ready)
                    do_precharge = 1'b1;

            end


            S_REFRESH: begin

                refresh_done = 1'b1;

            end


            default: begin

                // No command

            end

        endcase

    end

endmodule