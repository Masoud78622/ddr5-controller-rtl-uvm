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