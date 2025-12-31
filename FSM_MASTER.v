module FSM_MASTER (
    input wire       HCLK,
    input wire       HRESETn,
    input wire       HREADY,
    input wire       HRESP,
    input wire [4:0] opcode,
    output reg [1:0] HTRANS,
    output reg [2:0] HBRUST,
    output reg       HWRITE,
    output reg [2:0] HSIZE,
    output reg       address_ok,
    output reg       read_ok,
    output reg       write_ok
);
reg [2:0] current_state,
          next_state;
localparam IDLE_TRANS = 2'b00,
           BUSY       = 2'b01,
           NONSEQ     = 2'b10,
           SEQ        = 2'b11;
localparam IDLE             = 3'b000,
           PENDING          = 3'b001,
           TRANSFER_ADDRESS = 3'b010,
           TRANSFER_DATA    =3'b101,
           ERROR1           = 3'b011,
           ERROR2           = 3'b100;
localparam NOT   = 5'b0_0000,
           LB    = 5'b0_0001,
           LHW   = 5'b0_0010,
           LW    = 5'b0_0011,
           LDW   = 5'b0_0100,
           L4W   = 5'b0_0101,
           L8W   = 5'b0_0110,
           L16W  = 5'b0_0111,
           L32W  = 5'b0_1000,
           SB    = 5'b1_0001,
           SHW   = 5'b1_0010,
           SW    = 5'b1_0011,
           S4W   = 5'b1_0100,
           S8W   = 5'b1_0101,
           S16W  = 5'b1_0110,
           S32W  = 5'b1_0111,
           SDW   = 5'b1_1000;
always @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn)
        HWRITE <= 1'b0;
    else
        HWRITE <= (opcode[4]);
end
always @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn) begin
        HSIZE  <= 3'b000;
        HBRUST <= 3'b000;
        HTRANS <= IDLE_TRANS;
    end else begin
        case (opcode[3:0])
            4'b0001: begin
                HSIZE  <= 3'b000;
                HBRUST <= 3'b000;
                HTRANS <= NONSEQ;
            end
            4'b0010: begin
                HSIZE  <= 3'b001;
                HBRUST <= 3'b000;
                HTRANS <= NONSEQ;
            end
            4'b0011: begin
                HSIZE  <= 3'b010;
                HBRUST <= 3'b000;
                HTRANS <= NONSEQ;
            end
            4'b0100: begin
                HSIZE  <= 3'b011;
                HBRUST <= 3'b001;
                HTRANS <= SEQ;
            end
            4'b0101: begin
                HSIZE  <= 3'b100;
                HBRUST <= 3'b011;
                HTRANS <= SEQ;
            end
            4'b0110: begin
                HSIZE  <= 3'b101;
                HBRUST <= 3'b101;
                HTRANS <= SEQ;
            end
            4'b0111: begin
                HSIZE  <= 3'b110;
                HBRUST <= 3'b111;
                HTRANS <= SEQ;
            end
            4'b1000: begin
                HSIZE  <= 3'b111;
                HBRUST <= 3'b111;
                HTRANS <= BUSY;
            end
            default: begin
                HSIZE  <= 3'b000;
                HBRUST <= 3'b000;
                HTRANS <= IDLE_TRANS;
            end
        endcase
    end
end
always @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn)
        current_state <= IDLE;
    else
        current_state <= next_state;
end
always @(*)
 begin
    case (current_state)
        IDLE: begin
            if (opcode != 0)
                next_state = TRANSFER_ADDRESS;
            else
                next_state = IDLE;
         end
        TRANSFER_ADDRESS:
        begin
            if (opcode != 0)
            begin
                if (HREADY & !HRESP)
                begin
                    next_state = TRANSFER_DATA;
                end
                else if (HRESP)
                    next_state = ERROR1;
                else if (!HREADY & !HRESP)
                    next_state = PENDING;
            end
            else
                next_state = IDLE;
        end
        TRANSFER_DATA:
        begin
                if (HREADY & !HRESP)
                begin
                    if (opcode[2])
                    begin
                        next_state = TRANSFER_DATA;
                    end
                    else
                    begin
                        next_state=IDLE;
                    end
                end
                else if (HRESP)
                    next_state = ERROR1;
                else if (!HREADY & !HRESP)
                    next_state = PENDING;
         else
         begin
                    next_state = IDLE;
        end
        end
        PENDING: begin
            if (HREADY)
                next_state = TRANSFER_DATA;
            else if (HRESP)
                next_state = ERROR1;
            else
                next_state = PENDING;
        end
        ERROR1: next_state = ERROR2;
        ERROR2: next_state = IDLE;
        default: next_state = IDLE;
    endcase
end
always @(*) begin
    address_ok = 1'b0;
    write_ok = 1'b0;
    read_ok = 1'b0;
    case (current_state)
        TRANSFER_ADDRESS:
        begin
            address_ok=1'b1;
            if (opcode[4])
            begin
                write_ok = 1'b1;
            end
            else
            begin
                read_ok = 1'b1;
            end
        end
        TRANSFER_DATA:
        begin
            address_ok=1'b1;
            if (opcode[4])
            begin
                write_ok = 1'b1;
            end
            else
            begin
                read_ok = 1'b1;
            end
        end
        PENDING:
        begin
            if (opcode[4])
            begin
                write_ok = 1'b1;
            end
            else
            begin
                read_ok = 1'b1;
            end
        end
        ERROR1: begin
           address_ok=1'b1;
        end
        default:begin
            address_ok = 1'b0;
            write_ok = 1'b0;
            read_ok = 1'b0;
        end
    endcase
end
endmodule
