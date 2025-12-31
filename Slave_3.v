module Slave_3(
    input wire [31:0] HADDR,
    input wire [31:0] HDATA,
    input wire        HSEL_3,
    input wire        HWRITE,
    input wire [31:0] DATA_FROM_GPIO,
    input wire        HCLK,
    input wire        HRESETn,
    input wire        HREADY,
    output reg [31:0] ADDR_OUT_GPIO,
    output reg [31:0] HRDATA_3,
    output reg [31:0] DATA_TO_GPIO
);
always @(posedge HCLK or negedge HRESETn)
begin
    if (!HRESETn)
    begin
        ADDR_OUT_GPIO <= 'b0;
        HRDATA_3       <= 'b0;
        DATA_TO_GPIO  <= 'b0;
    end
    else
    begin
        if (HSEL_3 && HREADY)
        begin
            ADDR_OUT_GPIO <= HADDR;
            if (HWRITE)
            begin
                DATA_TO_GPIO <= HDATA;
            end
            else
            begin
                HRDATA_3 <= DATA_FROM_GPIO;
            end
        end
        else
        begin
            ADDR_OUT_GPIO <= ADDR_OUT_GPIO;
            HRDATA_3       <= HRDATA_3;
            DATA_TO_GPIO  <= DATA_TO_GPIO;
        end
    end
end
endmodule
