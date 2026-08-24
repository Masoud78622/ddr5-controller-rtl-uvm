`include "uvm_macros.svh"

import uvm_pkg::*;

class ddr5_agent extends uvm_agent;

    `uvm_component_utils(ddr5_agent)

    // =========================================================
    // UVM components
    // =========================================================

    ddr5_sequencer sequencer;
    ddr5_driver    driver;
    ddr5_monitor   monitor;
    ddr5_coverage  coverage;


    // =========================================================
    // Constructor
    // =========================================================

    function new(
        string name = "ddr5_agent",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    // =========================================================
    // Build phase
    // =========================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        monitor  = ddr5_monitor::type_id::create(
            "monitor",
            this
        );

        coverage = ddr5_coverage::type_id::create(
            "coverage",
            this
        );


        // Active agent contains driver + sequencer
        if (is_active == UVM_ACTIVE) begin

            sequencer = ddr5_sequencer::type_id::create(
                "sequencer",
                this
            );

            driver = ddr5_driver::type_id::create(
                "driver",
                this
            );

        end

    endfunction


    // =========================================================
    // Connect phase
    // =========================================================

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);


        if (is_active == UVM_ACTIVE) begin

            driver.seq_item_port.connect(
                sequencer.seq_item_export
            );

        end


        // Monitor → Coverage
        monitor.analysis_port.connect(
            coverage.analysis_export
        );

    endfunction

endclass