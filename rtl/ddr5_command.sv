module ddr5_command (

    input  logic        clk,
    input  logic        rst,

    // ---------------------------------------------------------
    // Command requests
    // ---------------------------------------------------------

    input  logic        request_activate,
    input  logic        request_read,
    input  logic        request_write,
    input  logic        request_precharge,
    input  logic        request_refresh,

    // ---------------------------------------------------------
    // Timing permissions
    // ---------------------------------------------------------

    input  logic        activate_ready,
    input  logic        read_ready,
    input  logic        write_ready,
    input  logic        precharge_ready,
    input  logic        refresh_ready,

    // ---------------------------------------------------------
    // Generated DRAM command
    // ---------------------------------------------------------

    output logic [2:0]  dram_cmd,

    output logic        command_valid

);


    // ---------------------------------------------------------
    // DDR-style command encoding
    // ---------------------------------------------------------

    localparam CMD_NOP       = 3'b000;
    localparam CMD_ACTIVATE  = 3'b001;
    localparam CMD_READ      = 3'b010;
    localparam CMD_WRITE     = 3'b011;
    localparam CMD_PRECHARGE = 3'b100;
    localparam CMD_REFRESH   = 3'b101;


    // ---------------------------------------------------------
    // Command generation
    // ---------------------------------------------------------

    always_comb begin

        dram_cmd      = CMD_NOP;
        command_valid = 1'b0;


        // -----------------------------------------------------
        // Refresh has highest priority
        // -----------------------------------------------------

        if (request_refresh && refresh_ready) begin

            dram_cmd      = CMD_REFRESH;
            command_valid = 1'b1;

        end


        // -----------------------------------------------------
        // Precharge
        // -----------------------------------------------------

        else if (request_precharge && precharge_ready) begin

            dram_cmd      = CMD_PRECHARGE;
            command_valid = 1'b1;

        end


        // -----------------------------------------------------
        // Activate
        // -----------------------------------------------------

        else if (request_activate && activate_ready) begin

            dram_cmd      = CMD_ACTIVATE;
            command_valid = 1'b1;

        end


        // -----------------------------------------------------
        // Read
        // -----------------------------------------------------

        else if (request_read && read_ready) begin

            dram_cmd      = CMD_READ;
            command_valid = 1'b1;

        end


        // -----------------------------------------------------
        // Write
        // -----------------------------------------------------

        else if (request_write && write_ready) begin

            dram_cmd      = CMD_WRITE;
            command_valid = 1'b1;

        end

    end

endmodule