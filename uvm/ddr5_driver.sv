`include "uvm_macros.svh"

import uvm_pkg::*;
import ddr5_transaction_pkg::*;

class ddr5_driver extends uvm_driver #(ddr5_transaction);

    `uvm_component_utils(ddr5_driver)

    virtual ddr5_if vif;


    function new(
        string name = "ddr5_driver",
        uvm_component parent = null
    );

        super.new(name, parent);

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
                "DDR5 interface was not provided to the driver"
            );

    endfunction


    task run_phase(uvm_phase phase);

        ddr5_transaction tr;

        forever begin

            seq_item_port.get_next_item(tr);

            drive_transaction(tr);

            seq_item_port.item_done();

        end

    endtask


    task drive_transaction(ddr5_transaction tr);

        // Wait until controller is ready
        @(posedge vif.clk);

        while (!vif.req_ready)
            @(posedge vif.clk);


        // Drive request
        vif.req_valid <= 1'b1;
        vif.req_write <= tr.write;
        vif.req_addr  <= tr.address;
        vif.req_wdata <= tr.write_data;


        @(posedge vif.clk);


        // Remove request
        vif.req_valid <= 1'b0;


        // Wait for completion
        while (!vif.req_done)
            @(posedge vif.clk);


        // Capture read data
        if (!tr.write)
            tr.read_data = vif.req_rdata;

        tr.response_valid = 1'b1;

    endtask

endclass