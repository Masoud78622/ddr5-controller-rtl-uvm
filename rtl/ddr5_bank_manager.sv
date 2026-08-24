module ddr5_bank_manager (

    input  logic        clk,
    input  logic        rst,

    // Bank selection
    input  logic [1:0]  bank_group,
    input  logic [1:0]  bank,

    // Commands from controller
    input  logic        activate,
    input  logic        precharge,

    // Row address
    input  logic [15:0] row_addr,

    // Status
    output logic        row_open,

    output logic [15:0] open_row

);

    // ---------------------------------------------------------
    // 16 banks
    // 4 bank groups × 4 banks
    // ---------------------------------------------------------

    logic [15:0] open_rows [0:15];

    logic [15:0] bank_index;

    integer i;


    // ---------------------------------------------------------
    // Convert BG + BA into a single bank index
    // ---------------------------------------------------------

    always_comb begin

        bank_index = {bank_group, bank};

    end


    // ---------------------------------------------------------
    // Bank state
    // ---------------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin

            for (i = 0; i < 16; i = i + 1) begin
                open_rows[i] <= 16'd0;
            end

        end

        else begin

            // ---------------------------------------------
            // ACTIVATE
            // ---------------------------------------------

            if (activate) begin

                open_rows[bank_index] <= row_addr;

            end


            // ---------------------------------------------
            // PRECHARGE
            // ---------------------------------------------

            if (precharge) begin

                open_rows[bank_index] <= 16'd0;

            end

        end

    end


    // ---------------------------------------------------------
    // Current bank status
    // ---------------------------------------------------------

    always_comb begin

        open_row = open_rows[bank_index];

        if (open_rows[bank_index] != 16'd0)
            row_open = 1'b1;
        else
            row_open = 1'b0;

    end

endmodule