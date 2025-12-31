module slave_1(
    input wire [31:0] HADDR,
    input wire [31:0] HDATA,
    input wire        HSEL_1,
    input wire        HWRITE,
    input wire [31:0] DATA_FROM_MEM,
    input wire        HCLK,
    input wire        HRESETn,
    input wire        HREADY,
    output reg [31:0] ADDR_OUT_MEM,
    output reg [31:0] HRDATA_1,
    output reg [31:0] DATA_TO_MEM
);
always @(posedge HCLK or negedge HRESETn)
begin
    if (!HRESETn)
    begin
        ADDR_OUT_MEM <= 'b0;
        HRDATA_1       <= 'b0;
        DATA_TO_MEM  <= 'b0;
    end
    else
    begin
        if (HSEL_1 && HREADY)
        begin
            ADDR_OUT_MEM <= HADDR;
            if (HWRITE)
            begin
                DATA_TO_MEM <= HDATA;
            end
            else
            begin
                HRDATA_1 <= DATA_FROM_MEM;
            end
        end
        else
        begin
            ADDR_OUT_MEM <= ADDR_OUT_MEM;
            HRDATA_1       <= HRDATA_1;
            DATA_TO_MEM  <= DATA_TO_MEM;
        end
    end
end
endmodule
