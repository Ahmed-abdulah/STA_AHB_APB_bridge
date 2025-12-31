module AHB_SYSTEM_WITH_APB_BRIDGE #(
    parameter N = 32,
    parameter PADDR_SIZE = 10,
    parameter PDATA_SIZE = 32,
    parameter SYNC_DEPTH = 3
)(
    input wire         HCLK,
    input wire         HRESETn,
    input wire         PCLK,
    input wire         PRESETn,
    input wire  [31:0] DATA_FROM_MEM,
    input wire  [31:0] DATA_FROM_CACHE,
    input wire  [31:0] DATA_FROM_GPIO,
    input wire  [4:0]  opcode,
    input wire  [31:0] ADDRESS,
    input wire  [N-1:0] DATA_EXTERNAL,
    output wire [31:0] DATA_OUT_TO_MAS,
    output wire [31:0] ADDR_OUT_MEM,
    output wire [31:0] ADDR_OUT_CACHE,
    output wire [31:0] ADDR_OUT_GPIO,
    output wire [31:0] DATA_TO_CACHE,
    output wire [31:0] DATA_TO_GPIO,
    output wire [31:0] DATA_TO_MEM,
    output wire                    PSEL,
    output wire                    PENABLE,
    output wire [2:0]              PPROT,
    output wire                    PWRITE,
    output wire [PDATA_SIZE/8-1:0] PSTRB,
    output wire [PADDR_SIZE-1:0]   PADDR,
    output wire [PDATA_SIZE-1:0]   PWDATA,
    input  wire [PDATA_SIZE-1:0]   PRDATA,
    input  wire                    PREADY,
    input  wire                    PSLVERR
);
    wire [31:0] HADDR;
    wire [31:0] HWDATA;
    wire [2:0]  HBRUST;
    wire [1:0]  HTRANS;
    wire [2:0]  HSIZE;
    wire        HWRITE;
    wire [3:0]  HPROT;
    reg         HSEL_1;
    reg         HSEL_2;
    reg         HSEL_3;
    reg         HSEL_APB;
    reg  [31:0] HRDATA;
    wire [31:0] HRDATA_1;
    wire [31:0] HRDATA_2;
    wire [31:0] HRDATA_3;
    wire [31:0] HRDATA_APB;
    reg         HREADY;
    wire        HREADY_1;
    wire        HREADY_2;
    wire        HREADY_3;
    wire        HREADY_APB;
    reg         HRESP;
    wire        HRESP_1;
    wire        HRESP_2;
    wire        HRESP_3;
    wire        HRESP_APB;
    assign HPROT = 4'b0011;
    always @(*) begin
        HSEL_1 = 1'b0;
        HSEL_2 = 1'b0;
        HSEL_3 = 1'b0;
        HSEL_APB = 1'b0;
        HRDATA = 32'b0;
        HRESP  = 1'b0;
        HREADY = 1'b1;
        case (HADDR[31:30])
            2'b00: begin  
                HSEL_1 = 1'b1;
                HRDATA = HRDATA_1;
                HRESP  = HRESP_1;
                HREADY = HREADY_1;
            end
            2'b01: begin  
                HSEL_2 = 1'b1;
                HRDATA = HRDATA_2;
                HRESP  = HRESP_2;
                HREADY = HREADY_2;
            end
            2'b10: begin  
                HSEL_3 = 1'b1;
                HRDATA = HRDATA_3;
                HRESP  = HRESP_3;
                HREADY = HREADY_3;
            end
            2'b11: begin  
                HSEL_APB = 1'b1;
                HRDATA = HRDATA_APB;
                HRESP  = HRESP_APB;
                HREADY = HREADY_APB;
            end
            default: begin
                HSEL_1 = 1'b0;
                HSEL_2 = 1'b0;
                HSEL_3 = 1'b0;
                HSEL_APB = 1'b0;
                HRDATA = 32'b0;
                HRESP  = 1'b0;
                HREADY = 1'b1;
            end
        endcase
    end
    MASTER #(.N(N)) master_inst (
        .HCLK(HCLK),
        .HRESETn(HRESETn),
        .HREADY(HREADY),
        .HRESP(HRESP),
        .HRDATA(HRDATA),
        .opcode(opcode),
        .ADDRESS(ADDRESS),
        .DATA_EXTERNAL(DATA_EXTERNAL),
        .HWDATA(HWDATA),
        .HADDR(HADDR),
        .HWRITE(HWRITE),
        .DATA_OUT_TO_MAS(DATA_OUT_TO_MAS),
        .HSIZE(HSIZE),
        .HBRUST(HBRUST),
        .HTRANS(HTRANS)
    );
    SLAVE slave_inst (
        .HCLK(HCLK),
        .HRESETn(HRESETn),
        .HADDR(HADDR),
        .HDATA(HWDATA),
        .HWRITE(HWRITE),
        .HBRUST(HBRUST),
        .HTRANS(HTRANS),
        .HSIZE(HSIZE),
        .HREADY(HREADY),
        .HSEL_1(HSEL_1),
        .HSEL_2(HSEL_2),
        .HSEL_3(HSEL_3),
        .DATA_FROM_MEM(DATA_FROM_MEM),
        .DATA_FROM_GPIO(DATA_FROM_GPIO),
        .DATA_FROM_CACHE(DATA_FROM_CACHE),
        .ADDR_OUT_MEM(ADDR_OUT_MEM),
        .ADDR_OUT_GPIO(ADDR_OUT_GPIO),
        .ADDR_OUT_CACHE(ADDR_OUT_CACHE),
        .DATA_TO_MEM(DATA_TO_MEM),
        .DATA_TO_GPIO(DATA_TO_GPIO),
        .DATA_TO_CACHE(DATA_TO_CACHE),
        .HRDATA_1(HRDATA_1),
        .HRDATA_2(HRDATA_2),
        .HRDATA_3(HRDATA_3),
        .HREADY_1(HREADY_1),
        .HREADY_2(HREADY_2),
        .HREADY_3(HREADY_3),
        .HRESP_1(HRESP_1),
        .HRESP_2(HRESP_2),
        .HRESP_3(HRESP_3)
    );
    ahb3lite_apb_bridge #(
        .HADDR_SIZE(32),
        .HDATA_SIZE(32),
        .PADDR_SIZE(PADDR_SIZE),
        .PDATA_SIZE(PDATA_SIZE),
        .SYNC_DEPTH(SYNC_DEPTH)
    ) apb_bridge_inst (
        .HRESETn(HRESETn),
        .HCLK(HCLK),
        .HSEL(HSEL_APB),
        .HADDR(HADDR),
        .HWDATA(HWDATA),
        .HRDATA(HRDATA_APB),
        .HWRITE(HWRITE),
        .HSIZE(HSIZE),
        .HBURST(HBRUST),
        .HPROT(HPROT),
        .HTRANS(HTRANS),
        .HMASTLOCK(1'b0),
        .HREADYOUT(HREADY_APB),
        .HREADY(HREADY),
        .HRESP(HRESP_APB),
        .PRESETn(PRESETn),
        .PCLK(PCLK),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PPROT(PPROT),
        .PWRITE(PWRITE),
        .PSTRB(PSTRB),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );
endmodule