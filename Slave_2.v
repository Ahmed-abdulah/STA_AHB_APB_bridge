module Slave_2(
    input wire [31:0] HADDR,
    input wire [31:0] HDATA,
    input wire        HSEL_2,
    input wire        HWRITE,
    input wire [31:0] DATA_FROM_CACHE,
    input wire        HCLK,
    input wire        HRESETn,
    input wire        HREADY,
    output reg [31:0] ADDR_OUT_CACHE,
    output reg [31:0] HRDATA_2,
    output reg [31:0] DATA_TO_CACHE
);
always @(posedge HCLK or negedge HRESETn)
begin
    if (!HRESETn)
    begin
        ADDR_OUT_CACHE <= 'b0;
        HRDATA_2       <= 'b0;
        DATA_TO_CACHE  <= 'b0;
    end
    else
    begin
        if (HSEL_2 && HREADY)
        begin
            ADDR_OUT_CACHE <= HADDR;
            if (HWRITE)
            begin
                DATA_TO_CACHE <= HDATA;
            end
            else
            begin
                HRDATA_2 <= DATA_FROM_CACHE;
            end
        end
        else
        begin
            ADDR_OUT_CACHE <= ADDR_OUT_CACHE;
            HRDATA_2       <= HRDATA_2;
            DATA_TO_CACHE  <= DATA_TO_CACHE;
        end
    end
end
endmodule
