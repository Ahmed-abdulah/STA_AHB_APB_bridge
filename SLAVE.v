module SLAVE(
    input wire        HCLK,
    input wire        HRESETn,
    input wire [31:0] HADDR,
    input wire [31:0] HDATA,
    input wire        HWRITE,
    input wire [2:0]  HBRUST,
    input wire [1:0]  HTRANS,
    input wire [2:0]  HSIZE,
    input wire        HREADY,
    input wire        HSEL_1,
    input wire        HSEL_2,
    input wire        HSEL_3,
    input wire [31:0] DATA_FROM_MEM,
    input wire [31:0] DATA_FROM_GPIO,
    input wire [31:0] DATA_FROM_CACHE,
    output wire [31:0] ADDR_OUT_MEM,
    output wire [31:0] ADDR_OUT_GPIO,
    output wire [31:0] ADDR_OUT_CACHE,
    output wire [31:0] DATA_TO_MEM,
    output wire [31:0] DATA_TO_GPIO,
    output wire [31:0] DATA_TO_CACHE,
    output wire [31:0] HRDATA_1,
    output wire [31:0] HRDATA_2,
    output wire [31:0] HRDATA_3,
    output wire        HREADY_1,
    output wire        HREADY_2,
    output wire        HREADY_3,
    output wire        HRESP_1,
    output wire        HRESP_2,
    output wire        HRESP_3
);
wire [31:0] incremented_address;
wire [31:0] HADDR_out_mux;
assign HADDR_out_mux = (HTRANS == 2'b11) ? incremented_address : HADDR;
Slave_FSM u_slave_fsm (
    .HCLK(HCLK),
    .HRESETn(HRESETn),
    .HADDR(HADDR_out_mux),
    .HBRUST(HBRUST),
    .HSIZE(HSIZE),
    .HTRANS(HTRANS),
    .incremented_address(incremented_address),
    .HREADY_1(HREADY_1),
    .HREADY_2(HREADY_2),
    .HREADY_3(HREADY_3),
    .HRESP_1(HRESP_1),
    .HRESP_2(HRESP_2),
    .HRESP_3(HRESP_3)
);
slave_1 u_slave_1 (
    .HADDR(HADDR_out_mux),
    .HDATA(HDATA),
    .HSEL_1(HSEL_1),
    .HWRITE(HWRITE),
    .DATA_FROM_MEM(DATA_FROM_MEM),
    .HCLK(HCLK),
    .HRESETn(HRESETn),
    .ADDR_OUT_MEM(ADDR_OUT_MEM),
    .HRDATA_1(HRDATA_1),
    .HREADY(HREADY),
    .DATA_TO_MEM(DATA_TO_MEM)
);
Slave_2 u_slave_2 (
    .HADDR(HADDR_out_mux),
    .HDATA(HDATA),
    .HSEL_2(HSEL_2),
    .HWRITE(HWRITE),
    .DATA_FROM_CACHE(DATA_FROM_CACHE),
    .HCLK(HCLK),
    .HRESETn(HRESETn),
    .ADDR_OUT_CACHE(ADDR_OUT_CACHE),
    .HRDATA_2(HRDATA_2),
    .HREADY(HREADY),
    .DATA_TO_CACHE(DATA_TO_CACHE)
);
Slave_3 u_slave_3 (
    .HADDR(HADDR_out_mux),
    .HDATA(HDATA),
    .HSEL_3(HSEL_3),
    .HWRITE(HWRITE),
    .DATA_FROM_GPIO(DATA_FROM_GPIO),
    .HCLK(HCLK),
    .HRESETn(HRESETn),
    .ADDR_OUT_GPIO(ADDR_OUT_GPIO),
    .HRDATA_3(HRDATA_3),
    .HREADY(HREADY),
    .DATA_TO_GPIO(DATA_TO_GPIO)
);
endmodule
