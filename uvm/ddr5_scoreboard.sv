`include "uvm_macros.svh"

import uvm_pkg::*;
import ddr5_transaction_pkg::*;

class ddr5_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(ddr5_scoreboard)

    // =========================================================
    // Monitor → Scoreboard
    // =========================================================

    uvm_analysis_imp #(ddr5_transaction, ddr5_scoreboard)
        analysis_export;


    // =========================================================
    // Reference memory
    // =========================================================

    bit [255:0] reference_memory [bit [31:0]];


    // =========================================================
    // Constructor
    // =========================================================

    function new(
        string name = "ddr5_scoreboard",
        uvm_component parent = null
    );

        super.new(name, parent);

        analysis_export = new("analysis_export", this);

    endfunction


    // =========================================================
    // Build phase
    // =========================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

    endfunction


    // =========================================================
    // Transaction checking
    // =========================================================

    function void write(ddr5_transaction tr);


        // -----------------------------------------------------
        // WRITE
        // -----------------------------------------------------

        if (tr.write) begin

            reference_memory[tr.address] = tr.write_data;

            `uvm_info(
                "SCOREBOARD",
                $sformatf(
                    "WRITE addr=0x%08h data=0x%064h",
                    tr.address,
                    tr.write_data
                ),
                UVM_MEDIUM
            );

        end


        // -----------------------------------------------------
        // READ
        // -----------------------------------------------------

        else begin

            if (reference_memory.exists(tr.address)) begin

                if (tr.read_data === reference_memory[tr.address]) begin

                    `uvm_info(
                        "SCOREBOARD",
                        $sformatf(
                            "READ PASS addr=0x%08h data=0x%064h",
                            tr.address,
                            tr.read_data
                        ),
                        UVM_MEDIUM
                    );

                end

                else begin

                    `uvm_error(
                        "READ_MISMATCH",
                        $sformatf(
                            "READ FAIL addr=0x%08h expected=0x%064h actual=0x%064h",
                            tr.address,
                            reference_memory[tr.address],
                            tr.read_data
                        )
                    );

                end

            end

            else begin

                `uvm_info(
                    "SCOREBOARD",
                    $sformatf(
                        "READ of previously unwritten address 0x%08h",
                        tr.address
                    ),
                    UVM_MEDIUM
                );

            end

        end

    endfunction

endclass