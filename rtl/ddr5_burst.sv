module ddr5_burst (

    input  logic        clk,
    input  logic        rst,

    // ---------------------------------------------------------
    // Burst control
    // ---------------------------------------------------------

    input  logic        burst_start,
    input  logic        burst_write,

    // ---------------------------------------------------------
    // Write data
    // ---------------------------------------------------------

    input  logic [63:0] write_data,
    output logic [63:0] write_beat,

    // ---------------------------------------------------------
    // Read data
    // ---------------------------------------------------------

    input  logic [63:0] read_beat,
    output logic [63:0] read_data,

    // ---------------------------------------------------------
    // Burst status
    // ---------------------------------------------------------

    output logic        burst_active,
    output logic        burst_done,

    output logic [3:0]  beat_count

);


    // ---------------------------------------------------------
    // BL16 = 16 beats
    // ---------------------------------------------------------

    localparam integer BURST_LENGTH = 16;


    // ---------------------------------------------------------
    // Burst state
    // ---------------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin

            burst_active <= 1'b0;
            burst_done   <= 1'b0;

            beat_count   <= 4'd0;

            write_beat   <= 64'd0;
            read_data    <= 64'd0;

        end

        else begin

            burst_done <= 1'b0;


            // -------------------------------------------------
            // Start burst
            // -------------------------------------------------

            if (burst_start && !burst_active) begin

                burst_active <= 1'b1;
                beat_count   <= 4'd0;

            end


            // -------------------------------------------------
            // Active burst
            // -------------------------------------------------

            else if (burst_active) begin

                if (burst_write) begin

                    write_beat <= write_data;

                end

                else begin

                    read_data <= read_beat;

                end


                // -------------------------------------------------
                // Last beat
                // -------------------------------------------------

                if (beat_count == BURST_LENGTH - 1) begin

                    burst_active <= 1'b0;
                    burst_done   <= 1'b1;
                    beat_count   <= 4'd0;

                end

                else begin

                    beat_count <= beat_count + 1'b1;

                end

            end

        end

    end

endmodule
