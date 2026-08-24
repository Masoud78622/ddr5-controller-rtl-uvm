module ddr5_arbiter (

    input  logic        clk,
    input  logic        rst,

    // ---------------------------------------------------------
    // Request inputs
    // ---------------------------------------------------------

    input  logic [3:0]  request_valid,

    // ---------------------------------------------------------
    // Selected request
    // ---------------------------------------------------------

    output logic        grant_valid,
    output logic [1:0]  grant_index,

    // ---------------------------------------------------------
    // Request completed
    // ---------------------------------------------------------

    input  logic        request_done

);


    // ---------------------------------------------------------
    // Round-robin pointer
    // ---------------------------------------------------------

    logic [1:0] priority_ptr;


    integer i;
    integer index;


    // ---------------------------------------------------------
    // Arbitration
    // ---------------------------------------------------------

    always_comb begin

        grant_valid = 1'b0;
        grant_index = priority_ptr;

        // Search starting from priority pointer
        for (i = 0; i < 4; i = i + 1) begin

            index = priority_ptr + i;

            if (index >= 4)
                index = index - 4;

            if (!grant_valid && request_valid[index]) begin

                grant_valid = 1'b1;
                grant_index = index[1:0];

            end

        end

    end


    // ---------------------------------------------------------
    // Update priority
    // ---------------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin

            priority_ptr <= 2'd0;

        end

        else if (grant_valid && request_done) begin

            if (grant_index == 2'd3)
                priority_ptr <= 2'd0;
            else
                priority_ptr <= grant_index + 1'b1;

        end

    end

endmodule