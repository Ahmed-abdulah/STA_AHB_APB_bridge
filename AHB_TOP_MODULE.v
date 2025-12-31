module AHB_TOP_MODULE #(parameter N =32)(
    input wire         HCLK,
    input wire         HRESETn,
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
    output wire [31:0] DATA_TO_MEM
);
    wire [31:0] HADDR;
    wire [31:0] HDATA;
    wire [2:0]  HBRUST;
    wire [1:0]  HTRANS;
    wire [2:0]  HSIZE;
    wire        HWRITE;
    reg       HSEL_1;
    reg       HSEL_2;
    reg       HSEL_3;
    reg [31:0] HRDATA;
    wire [31:0] HRDATA_1;
    wire [31:0] HRDATA_2;
    wire [31:0] HRDATA_3;
    reg       HREADY;
    wire      HREADY_1;
    wire      HREADY_2;
    wire      HREADY_3;
    reg       HRESP;
    wire      HRESP_1;
    wire      HRESP_2;
    wire      HRESP_3;
    always @(*) begin
        HSEL_1 = 1'b0;
        HSEL_2 = 1'b0;
        HSEL_3 = 1'b0;
        HRDATA = 32'b0;
        HRESP  = 1'b0;
        HREADY = 1'b0;
        case (HADDR[31:30])
            2'b00: begin
                HSEL_1 = 1'b1;
                HSEL_2 = 1'b0;
                HSEL_3 = 1'b0;
                HRDATA = HRDATA_1;
                HRESP  = HRESP_1;
                HREADY = HREADY_1;
            end
            2'b01: begin
                HSEL_1 = 1'b0;
                HSEL_2 = 1'b1;
                HSEL_3 = 1'b0;
                HRDATA = HRDATA_2;
                HRESP  = HRESP_2;
                HREADY = HREADY_2;
            end
            2'b10: begin
                HSEL_1 = 1'b0;
                HSEL_2 = 1'b0;
                HSEL_3 = 1'b1;
                HRDATA = HRDATA_3;
                HRESP  = HRESP_3;
                HREADY = HREADY_3;
            end
            default: begin
                HSEL_1 = 1'b0;
                HSEL_2 = 1'b0;
                HSEL_3 = 1'b0;
                HRDATA = 32'b0;
                HRESP  = 1'b0;
                HREADY = 1'b0;
            end
        endcase
    end
    MASTER #(.N(N)) master_inst  (
        .HCLK(HCLK),
        .HRESETn(HRESETn),
        .HREADY(HREADY),
        .HRESP(HRESP),
        .HRDATA(HRDATA),
        .opcode(opcode),
        .ADDRESS(ADDRESS),
        .DATA_EXTERNAL(DATA_EXTERNAL),
        .HWDATA(HDATA),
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
        .HDATA(HDATA),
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
endmodule
