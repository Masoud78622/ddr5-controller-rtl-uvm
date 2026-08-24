package ddr5_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // =========================================================
    // Transaction
    // =========================================================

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


    // =========================================================
    // Sequencer
    // =========================================================

    class ddr5_sequencer extends uvm_sequencer #(ddr5_transaction);

        `uvm_component_utils(ddr5_sequencer)

        function new(
            string name = "ddr5_sequencer",
            uvm_component parent = null
        );
            super.new(name, parent);
        endfunction

    endclass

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
                "DDR5 interface was not provided to driver"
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

        @(posedge vif.clk);

        while (!vif.req_ready)
            @(posedge vif.clk);

        vif.req_valid <= 1'b1;
        vif.req_write <= tr.write;
        vif.req_addr  <= tr.address;
        vif.req_wdata <= tr.write_data;

        @(posedge vif.clk);

        vif.req_valid <= 1'b0;

        while (!vif.req_done)
            @(posedge vif.clk);

        if (!tr.write)
            tr.read_data = vif.req_rdata;

        tr.response_valid = 1'b1;

    endtask

endclass

class ddr5_sequence extends uvm_sequence #(ddr5_transaction);

    `uvm_object_utils(ddr5_sequence)


    function new(string name = "ddr5_sequence");

        super.new(name);

    endfunction


    task body();

        ddr5_transaction tr;


        // =====================================================
        // 10 WRITE transactions
        // =====================================================

        repeat (10) begin

            tr = ddr5_transaction::type_id::create("write_tr");

            start_item(tr);

            if (!tr.randomize() with {
                write == 1'b1;
            }) begin

                `uvm_error(
                    "RANDFAIL",
                    "Failed to randomize WRITE transaction"
                )

            end

            finish_item(tr);

        end


        // =====================================================
        // 10 READ transactions
        // =====================================================

        repeat (10) begin

            tr = ddr5_transaction::type_id::create("read_tr");

            start_item(tr);

            if (!tr.randomize() with {
                write == 1'b0;
            }) begin

                `uvm_error(
                    "RANDFAIL",
                    "Failed to randomize READ transaction"
                )

            end

            finish_item(tr);

        end

    endtask

endclass

class ddr5_monitor extends uvm_monitor;

    `uvm_component_utils(ddr5_monitor)

    virtual ddr5_if vif;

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

                tr.write      = vif.req_write;
                tr.address    = vif.req_addr;
                tr.write_data = vif.req_wdata;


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

class ddr5_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(ddr5_scoreboard)

    uvm_analysis_imp #(ddr5_transaction, ddr5_scoreboard)
        analysis_export;

    bit [255:0] reference_memory [bit [31:0]];

    function new(
        string name = "ddr5_scoreboard",
        uvm_component parent = null
    );

        super.new(name, parent);

        analysis_export = new("analysis_export", this);

    endfunction


    function void write(ddr5_transaction tr);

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

        else begin

            if (reference_memory.exists(tr.address)) begin

                if (tr.read_data === reference_memory[tr.address]) begin

                    `uvm_info(
                        "READ_PASS",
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
                        "READ_FAIL",
                        $sformatf(
                            "addr=0x%08h expected=0x%064h actual=0x%064h",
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
                        "Read from unwritten address 0x%08h",
                        tr.address
                    ),
                    UVM_MEDIUM
                );

            end

        end

    endfunction

endclass

class ddr5_coverage extends uvm_subscriber #(ddr5_transaction);

    `uvm_component_utils(ddr5_coverage)

    bit        is_write;
    bit [31:0] address;


    // =========================================================
    // Coverage model
    // =========================================================

    covergroup ddr5_cg;

        option.per_instance = 1;


        // -----------------------------------------------------
        // READ / WRITE
        // -----------------------------------------------------

        cp_operation: coverpoint is_write {

            bins READ  = {0};
            bins WRITE = {1};

        }


        // -----------------------------------------------------
        // Bank Group
        // -----------------------------------------------------

        cp_bank_group: coverpoint address[31:30] {

            bins BG0 = {0};
            bins BG1 = {1};
            bins BG2 = {2};
            bins BG3 = {3};

        }


        // -----------------------------------------------------
        // Bank
        // -----------------------------------------------------

        cp_bank: coverpoint address[29:28] {

            bins BANK0 = {0};
            bins BANK1 = {1};
            bins BANK2 = {2};
            bins BANK3 = {3};

        }


        // -----------------------------------------------------
        // Cross coverage
        // -----------------------------------------------------

        operation_x_bank_group:
            cross cp_operation, cp_bank_group;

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
    // Analysis callback
    // =========================================================

    virtual function void write(ddr5_transaction t);

        is_write = t.write;
        address  = t.address;

        ddr5_cg.sample();

    endfunction

endclass

class ddr5_agent extends uvm_agent;

    `uvm_component_utils(ddr5_agent)

    ddr5_sequencer sequencer;
    ddr5_driver    driver;
    ddr5_monitor   monitor;
    ddr5_coverage  coverage;


    function new(
        string name = "ddr5_agent",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        monitor = ddr5_monitor::type_id::create(
            "monitor",
            this
        );

        coverage = ddr5_coverage::type_id::create(
            "coverage",
            this
        );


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


    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        if (is_active == UVM_ACTIVE) begin

            driver.seq_item_port.connect(
                sequencer.seq_item_export
            );

        end


        monitor.analysis_port.connect(
            coverage.analysis_export
        );

    endfunction

endclass

class ddr5_env extends uvm_env;

    `uvm_component_utils(ddr5_env)

    // =========================================================
    // Environment components
    // =========================================================

    ddr5_agent      agent;
    ddr5_scoreboard scoreboard;


    // =========================================================
    // Constructor
    // =========================================================

    function new(
        string name = "ddr5_env",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    // =========================================================
    // Build phase
    // =========================================================

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        agent = ddr5_agent::type_id::create(
            "agent",
            this
        );

        scoreboard = ddr5_scoreboard::type_id::create(
            "scoreboard",
            this
        );

        // We need the driver active
        agent.is_active = UVM_ACTIVE;

    endfunction


    // =========================================================
    // Connect phase
    // =========================================================

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        // Monitor → Scoreboard
        agent.monitor.analysis_port.connect(
            scoreboard.analysis_export
        );

    endfunction

endclass

class ddr5_test extends uvm_test;

    `uvm_component_utils(ddr5_test)

    ddr5_env env;


    function new(
        string name = "ddr5_test",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        env = ddr5_env::type_id::create(
            "env",
            this
        );

    endfunction


    task run_phase(uvm_phase phase);

        ddr5_sequence seq;

        phase.raise_objection(this);

        `uvm_info(
            "TEST",
            "Starting DDR5 UVM test",
            UVM_LOW
        )


        seq = ddr5_sequence::type_id::create(
            "seq"
        );

        seq.start(env.agent.sequencer);


        `uvm_info(
            "TEST",
            "DDR5 UVM sequence completed",
            UVM_LOW
        )

        phase.drop_objection(this);

    endtask

endclass

endpackage