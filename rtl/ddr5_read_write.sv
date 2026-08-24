module ddr5_read_write (

    input  logic        clk,
    input  logic        rst,

    // ---------------------------------------------------------
    // Request
    // ---------------------------------------------------------

    input  logic        request_valid,
    input  logic        request_write,

    input  logic [255:0] write_data,

    // ---------------------------------------------------------
    // DRAM data
    // ---------------------------------------------------------

    input  logic [255:0] dram_read_data,

    output logic [255:0] dram_write_data,

    // ---------------------------------------------------------
    // Control
    // ---------------------------------------------------------

    output logic        read_enable,
    output logic        write_enable,

    // ---------------------------------------------------------
    // Response
    // ---------------------------------------------------------

    output logic [255:0] read_data,
    output logic        data_valid

);


    // ---------------------------------------------------------
    // Data path
    // ---------------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin

            dram_write_data <= 64'd0;

            read_data       <= 64'd0;

            read_enable     <= 1'b0;
            write_enable    <= 1'b0;

            data_valid      <= 1'b0;

        end

        else begin

            // Default: pulses are one clock long
            read_enable  <= 1'b0;
            write_enable <= 1'b0;
            data_valid   <= 1'b0;


            // -------------------------------------------------
            // Write request
            // -------------------------------------------------

            if (request_valid && request_write) begin

                dram_write_data <= write_data;

                write_enable <= 1'b1;

            end


            // -------------------------------------------------
            // Read request
            // -------------------------------------------------

            else if (request_valid && !request_write) begin

                read_enable <= 1'b1;

            end


            // -------------------------------------------------
            // Capture DRAM read data
            // -------------------------------------------------

            if (read_enable) begin

                read_data  <= dram_read_data;

                data_valid <= 1'b1;

            end

        end

    end

endmodule