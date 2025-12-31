module MASTER #(parameter N =32)(
input wire        HCLK,
input wire        HRESETn,
input wire        HREADY,
input wire        HRESP,
input wire [31:0] HRDATA,
input wire [4:0] opcode,
input wire [31:0] ADDRESS,
input wire [N-1:0] DATA_EXTERNAL,
output wire [31:0] HWDATA,
output wire [31:0]  HADDR,
output wire        HWRITE,
output reg [31:0] DATA_OUT_TO_MAS ,
output wire [2:0]  HSIZE,
output wire [2:0]  HBRUST,
output wire [1:0]  HTRANS
);
wire address_ok,
     read_ok,
     write_ok;
localparam DEPTH = N>>5;
integer i;
reg [31:0] Data_IN_REG [DEPTH-1:0];
reg [3:0] counter ;
always @(posedge HCLK , negedge HRESETn)
begin
if (!HRESETn) begin
    counter <=4'b0;
end
else begin
 if (HTRANS == 2'b11)
begin
    if (counter == DEPTH - 1)
        counter <= 4'b0;
    else
        counter <= counter + 1;
end
end
end
assign HWDATA = (HTRANS==2'b11)?Data_IN_REG [counter]:DATA_EXTERNAL ;
assign  HADDR=(address_ok)?ADDRESS:HADDR;
FSM_MASTER fsm_master_ins (
    .HCLK(HCLK),
    .HRESETn(HRESETn),
    .HREADY(HREADY),
    .HRESP(HRESP),
    .HTRANS(HTRANS),
    .HBRUST(HBRUST),
    .HSIZE(HSIZE),
    .HWRITE (HWRITE),
    .address_ok(address_ok),
    .read_ok(read_ok),
    .write_ok(write_ok),
    .opcode(opcode)
);
always @(posedge HCLK , negedge HRESETn)
begin
if(!HRESETn)
    begin
        for (i=0 ; i<DEPTH ; i=i+1)
        begin
          Data_IN_REG [i] <= 'b0;
        end
         DATA_OUT_TO_MAS<=32'b0;
    end
else
begin
    if(write_ok == 1'b1)
    begin
        for (i=0 ; i<DEPTH ; i=i+1)
        begin
          Data_IN_REG [i] <= DATA_EXTERNAL [((i*32)) +: 32];
        end
    end
    else if (read_ok)
    begin
        DATA_OUT_TO_MAS<=HRDATA;
    end
end
end
endmodule