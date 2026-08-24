`include "uvm_macros.svh"

import uvm_pkg::*;
import ddr5_transaction_pkg::*;

class ddr5_monitor extends uvm_monitor;

    `uvm_component_utils(ddr5_monitor)

    // Virtual interface
    virtual ddr5_if vif;

    // Analysis port
    uvm_analysis_port #(ddr5_transaction) analysis_port;


    function new(
        string name = "ddr5_monitor",
        uvm_component parent = null
    );

        super.new(name, parent);

        analysis_port = new("analysis_port", this);

    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual ddr5_if)::get(
                this,
                "",
                "vif",
                vif
            ))

            `uvm_fatal(
                "NOVIF",
                "DDR5 interface was not provided to monitor"
            );

    endfunction


    task run_phase(uvm_phase phase);

        ddr5_transaction tr;

        forever begin

            @(posedge vif.clk);

            if (vif.req_valid && vif.req_ready) begin

                tr = ddr5_transaction::type_id::create(
                    "monitored_transaction"
                );

                tr.write     = vif.req_write;
                tr.address   = vif.req_addr;
                tr.write_data = vif.req_wdata;

                // Wait for controller completion
                while (!vif.req_done)
                    @(posedge vif.clk);

                if (!tr.write)
                    tr.read_data = vif.req_rdata;

                tr.response_valid = 1'b1;

                analysis_port.write(tr);

            end

        end

    endtask

endclass