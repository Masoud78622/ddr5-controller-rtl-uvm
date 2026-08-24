module ddr5_address_map (

    input  logic [31:0] address,

    output logic [1:0]  bank_group,
    output logic [1:0]  bank,
    output logic [15:0] row,
    output logic [9:0]  column

);

    always_comb begin

        // Address mapping for our DDR5 controller model
        bank_group = address[31:30];

        bank       = address[29:28];

        row        = address[27:12];

        column     = address[11:2];

    end

endmodule