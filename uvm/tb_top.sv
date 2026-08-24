`timescale 1ns/1ps

import uvm_pkg::*;
import ddr5_pkg::*;

module tb_top;

    logic clk;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    ddr5_if ddr5_vif(clk);

    // DUT
    ddr5_controller dut (
        .clk       (clk),
        .rst       (ddr5_vif.rst),

        .req_valid (ddr5_vif.req_valid),
        .req_write (ddr5_vif.req_write),
        .req_addr  (ddr5_vif.req_addr),
        .req_wdata (ddr5_vif.req_wdata),

        .req_rdata (ddr5_vif.req_rdata),
        .req_ready (ddr5_vif.req_ready),
        .req_done  (ddr5_vif.req_done),

        .dram_bank_group (),
        .dram_bank       (),
        .dram_row        (),
        .dram_column     (),
        .dram_cmd        (),
        .dram_wdata      (),
        .dram_rdata      (256'd0)
    );

    initial begin

        ddr5_vif.rst       = 1'b1;
        ddr5_vif.req_valid = 1'b0;
        ddr5_vif.req_write = 1'b0;
        ddr5_vif.req_addr  = 32'd0;
        ddr5_vif.req_wdata = 256'd0;

        uvm_config_db#(virtual ddr5_if)::set(
            null,
            "*",
            "vif",
            ddr5_vif
        );

        run_test("ddr5_test");

    end

    initial begin

        repeat (5)
            @(posedge clk);

        ddr5_vif.rst = 1'b0;

    end

endmodule