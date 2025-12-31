module Slave_FSM(
    input wire        HCLK,
    input wire        HRESETn,
    input wire [31:0] HADDR,
    input wire [2:0]  HBRUST,
    input wire [2:0]  HSIZE,
    input wire [1:0]  HTRANS,
    output reg [31:0] incremented_address,
    output reg HREADY_1,
    output reg HREADY_2,
    output reg HREADY_3,
    output reg HRESP_1,
    output reg HRESP_2,
    output reg HRESP_3
);
wire [1:0] sel;
assign sel = HADDR [31:30];
localparam Slave_1 = 2'b00,
           Slave_2 = 2'b01,
           Slave_3 = 2'b10;
localparam  IDLE = 2'b00,
            BUSY = 2'b01,
            NONSEQ = 2'b10,
            SEQ = 2'b11;
localparam SINGLE  = 3'b000,
           INCR    = 3'b001,
           INCR4   = 3'b011,
           INCR8   = 3'b101,
           INCR16  = 3'b111;
always @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn) begin
        {HRESP_1, HRESP_2, HRESP_3} <= 3'b0;
        {HREADY_1, HREADY_2, HREADY_3} <= 3'b111;
    end else begin
        case (sel)
            Slave_1: begin
                {HRESP_1, HRESP_2, HRESP_3} <= 3'b0;
                if (HSIZE > 4) begin
                    {HREADY_1, HREADY_2, HREADY_3} <= 3'b011;
                end else begin
                    {HREADY_1, HREADY_2, HREADY_3} <= 3'b111;
                end
            end
            Slave_2: begin
                if (HADDR[29:26] != 4'b0000) begin
                    {HRESP_1, HRESP_2, HRESP_3} <= 3'b010;
                end else begin
                    {HRESP_1, HRESP_2, HRESP_3} <= 3'b000;
                end
                if (HSIZE > 2) begin
                    {HREADY_1, HREADY_2, HREADY_3} <= 3'b101;
                end else begin
                    {HREADY_1, HREADY_2, HREADY_3} <= 3'b111;
                end
            end
            Slave_3: begin
                if (HADDR[29:18] != 12'b0) begin
                    {HRESP_1, HRESP_2, HRESP_3} <= 3'b001;
                end else begin
                    {HRESP_1, HRESP_2, HRESP_3} <= 3'b000;
                end
                if (HSIZE > 2) begin
                    {HREADY_1, HREADY_2, HREADY_3} <= 3'b110;
                end else begin
                    {HREADY_1, HREADY_2, HREADY_3} <= 3'b111;
                end
            end
            default: begin {HRESP_1, HRESP_2, HRESP_3} <= 3'b0;
                           {HREADY_1, HREADY_2, HREADY_3} <= 3'b111;
                     end
        endcase
    end
end
reg [1:0] state_incr;
always @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn) begin
        state_incr <= IDLE;
        incremented_address <= HADDR;
    end else begin
        case (HTRANS)
            SEQ: begin
                state_incr <= SEQ;
                case (HBRUST)
                    SINGLE: incremented_address <= incremented_address;
                    INCR: incremented_address <= incremented_address + (2 * HSIZE);
                    INCR4: incremented_address <= incremented_address + 4;
                    INCR8: incremented_address <= incremented_address + 8;
                    INCR16: incremented_address <= incremented_address + 16;
                    default: incremented_address <= incremented_address;
                endcase
            end
            BUSY: begin
                state_incr <= BUSY;
                incremented_address <= incremented_address;
            end
            default: begin
                state_incr <= IDLE;
                incremented_address <= HADDR;
            end
        endcase
    end
end
endmodule
