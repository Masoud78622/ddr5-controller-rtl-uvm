package ddr5_transaction_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class ddr5_transaction extends uvm_sequence_item;

        rand bit         write;
        rand bit [31:0]  address;
        rand bit [255:0] write_data;

        bit [255:0] read_data;
        bit         response_valid;


        `uvm_object_utils_begin(ddr5_transaction)

            `uvm_field_int(write,           UVM_ALL_ON)
            `uvm_field_int(address,         UVM_ALL_ON)
            `uvm_field_int(write_data,      UVM_ALL_ON)
            `uvm_field_int(read_data,       UVM_ALL_ON)
            `uvm_field_int(response_valid,  UVM_ALL_ON)

        `uvm_object_utils_end


        function new(string name = "ddr5_transaction");

            super.new(name);

        endfunction


        constraint address_alignment {

            address[1:0] == 2'b00;

        }


        constraint write_data_constraint {

            if (!write)
                write_data == 256'd0;

        }

    endclass

endpackage