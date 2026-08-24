`include "uvm_macros.svh"

import uvm_pkg::*;
import ddr5_transaction_pkg::*;

class ddr5_sequence extends uvm_sequence #(ddr5_transaction);

    `uvm_object_utils(ddr5_sequence)


    function new(string name = "ddr5_sequence");

        super.new(name);

    endfunction


    task body();

        ddr5_transaction tr;


        // =====================================================
        // WRITE TRANSACTIONS
        // =====================================================

        repeat (10) begin

            tr = ddr5_transaction::type_id::create("write_tr");

            start_item(tr);

            assert(tr.randomize() with {
                write == 1'b1;
            });

            finish_item(tr);

        end


        // =====================================================
        // READ TRANSACTIONS
        // =====================================================

        repeat (10) begin

            tr = ddr5_transaction::type_id::create("read_tr");

            start_item(tr);

            assert(tr.randomize() with {
                write == 1'b0;
            });

            finish_item(tr);

        end

    endtask

endclass