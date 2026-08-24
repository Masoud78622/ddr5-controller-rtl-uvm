`include "uvm_macros.svh"

import uvm_pkg::*;
import ddr5_transaction_pkg::*;

class ddr5_coverage extends uvm_subscriber #(ddr5_transaction);

    `uvm_component_utils(ddr5_coverage)


    // =========================================================
    // Sampled transaction fields
    // =========================================================

    bit         is_write;
    bit [31:0]  address;
    bit [255:0] write_data;


    // =========================================================
    // Coverage
    // =========================================================

    covergroup ddr5_cg;

        option.per_instance = 1;


        // -----------------------------------------------------
        // Read / Write coverage
        // -----------------------------------------------------

        cp_operation: coverpoint is_write {

            bins READ  = {0};
            bins WRITE = {1};

        }


        // -----------------------------------------------------
        // Bank-group coverage
        // -----------------------------------------------------

        cp_bank_group: coverpoint address[31:30] {

            bins BG0 = {0};
            bins BG1 = {1};
            bins BG2 = {2};
            bins BG3 = {3};

        }


        // -----------------------------------------------------
        // Bank coverage
        // -----------------------------------------------------

        cp_bank: coverpoint address[29:28] {

            bins BANK0 = {0};
            bins BANK1 = {1};
            bins BANK2 = {2};
            bins BANK3 = {3};

        }


        // -----------------------------------------------------
        // Read/Write × Bank Group
        // -----------------------------------------------------

        operation_x_bank_group:
            cross cp_operation, cp_bank_group;


        // -----------------------------------------------------
        // Read/Write × Bank
        // -----------------------------------------------------

        operation_x_bank:
            cross cp_operation, cp_bank;

    endgroup


    // =========================================================
    // Constructor
    // =========================================================

    function new(
        string name = "ddr5_coverage",
        uvm_component parent = null
    );

        super.new(name, parent);

        ddr5_cg = new();

    endfunction


    // =========================================================
    // Receive transaction from monitor
    // =========================================================

    virtual function void write(ddr5_transaction t);

        is_write      = t.write;
        address    = t.address;
        write_data = t.write_data;

        ddr5_cg.sample();

    endfunction


endclass