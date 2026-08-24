interface ddr5_if(input logic clk);

    logic rst;

    // User request interface
    logic        req_valid;
    logic        req_write;
    logic [31:0] req_addr;
    logic [255:0] req_wdata;

    logic [255:0] req_rdata;
    logic        req_ready;
    logic        req_done;

endinterface
