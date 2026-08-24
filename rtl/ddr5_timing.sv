module ddr5_timing (

    input  logic       clk,
    input  logic       rst,

    // Timing requests
    input  logic       start_activate,
    input  logic       start_read,
    input  logic       start_write,
    input  logic       start_precharge,
    input  logic       start_refresh,

    // Timing status
    output logic       activate_ready,
    output logic       read_ready,
    output logic       write_ready,
    output logic       precharge_ready,
    output logic       refresh_ready

);

    // ---------------------------------------------------------
    // Educational timing values
    // These are controller-model cycles, NOT JEDEC DDR5 values.
    // ---------------------------------------------------------

    localparam integer TRCD = 2;
    localparam integer TRAS = 4;
    localparam integer TRP  = 2;
    localparam integer TRFC = 8;

    integer trcd_counter;
    integer tras_counter;
    integer trp_counter;
    integer trfc_counter;


    // ---------------------------------------------------------
    // Timing counters
    // ---------------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin

            trcd_counter <= 0;
            tras_counter <= 0;
            trp_counter  <= 0;
            trfc_counter <= 0;

        end

        else begin

            // ---------------------------------------------
            // Count down
            // ---------------------------------------------

            if (trcd_counter > 0)
                trcd_counter <= trcd_counter - 1;

            if (tras_counter > 0)
                tras_counter <= tras_counter - 1;

            if (trp_counter > 0)
                trp_counter <= trp_counter - 1;

            if (trfc_counter > 0)
                trfc_counter <= trfc_counter - 1;


            // ---------------------------------------------
            // Start ACTIVATE timing
            // ---------------------------------------------

            if (start_activate) begin

                trcd_counter <= TRCD;
                tras_counter <= TRAS;

            end


            // ---------------------------------------------
            // Start PRECHARGE timing
            // ---------------------------------------------

            if (start_precharge) begin

                trp_counter <= TRP;

            end


            // ---------------------------------------------
            // Start REFRESH timing
            // ---------------------------------------------

            if (start_refresh) begin

                trfc_counter <= TRFC;

            end

        end

    end


    // ---------------------------------------------------------
    // Timing status
    // ---------------------------------------------------------

    always_comb begin

        activate_ready  = (trp_counter  == 0);

        read_ready      = (trcd_counter == 0) &&
                          (tras_counter > 0) &&
                          (trfc_counter == 0);

        write_ready     = (trcd_counter == 0) &&
                          (tras_counter > 0) &&
                          (trfc_counter == 0);

        precharge_ready = (tras_counter == 0);

        refresh_ready   = (trfc_counter == 0);

    end

endmodule