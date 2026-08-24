module ddr5_refresh (

    input  logic       clk,
    input  logic       rst,

    // Refresh timing
    output logic       refresh_request,

    // Controller acknowledges that refresh was performed
    input  logic       refresh_done

);

    // ---------------------------------------------------------
    // Educational refresh interval
    // NOT an actual DDR5 JEDEC value.
    // ---------------------------------------------------------

    localparam integer REFRESH_INTERVAL = 100;

    integer refresh_counter;


    // ---------------------------------------------------------
    // Refresh counter
    // ---------------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin

            refresh_counter <= REFRESH_INTERVAL;
            refresh_request <= 1'b0;

        end

        else begin

            // -------------------------------------------------
            // Refresh completed
            // -------------------------------------------------

            if (refresh_done) begin

                refresh_counter <= REFRESH_INTERVAL;
                refresh_request <= 1'b0;

            end

            // -------------------------------------------------
            // Counter expired
            // -------------------------------------------------

            else if (refresh_counter == 0) begin

                refresh_request <= 1'b1;

            end

            // -------------------------------------------------
            // Count down
            // -------------------------------------------------

            else begin

                refresh_counter <= refresh_counter - 1;

            end

        end

    end

endmodule