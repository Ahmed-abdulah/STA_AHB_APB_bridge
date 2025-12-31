module apb_timer (
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [7:0]  PADDR,
    input  wire [31:0] PWDATA,
    input  wire [3:0]  PSTRB,
    output reg  [31:0] PRDATA,
    output reg         PREADY,
    output reg         PSLVERR,
    output wire        timer_irq
);
    localparam TIMER_CTRL    = 8'h00;
    localparam TIMER_COUNT   = 8'h04;
    localparam TIMER_COMPARE = 8'h08;
    localparam TIMER_STATUS  = 8'h0C;
    reg [31:0] control_reg;
    reg [31:0] count_reg;
    reg [31:0] compare_reg;
    reg [31:0] status_reg;
    wire timer_enable = control_reg[0];
    wire timer_reset  = control_reg[1];
    assign timer_irq = (count_reg >= compare_reg) && control_reg[2];
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            count_reg <= 32'b0;
        end
        else begin
            if (timer_reset) begin
                count_reg <= 32'b0;
            end
            else if (timer_enable) begin
                count_reg <= count_reg + 1;
            end
        end
    end
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PRDATA <= 32'b0;
            PREADY <= 1'b1;
            PSLVERR <= 1'b0;
            control_reg <= 32'b0;
            compare_reg <= 32'hFFFF_FFFF;
            status_reg <= 32'b0;
        end
        else begin
            if (PSEL && PENABLE && PREADY) begin
                if (PWRITE) begin
                    case (PADDR)
                        TIMER_CTRL:    control_reg <= PWDATA;
                        TIMER_COUNT:   count_reg <= PWDATA;
                        TIMER_COMPARE: compare_reg <= PWDATA;
                        TIMER_STATUS:  status_reg <= PWDATA;
                        default:       PSLVERR <= 1'b1;
                    endcase
                end
                else begin
                    case (PADDR)
                        TIMER_CTRL:    PRDATA <= control_reg;
                        TIMER_COUNT:   PRDATA <= count_reg;
                        TIMER_COMPARE: PRDATA <= compare_reg;
                        TIMER_STATUS:  PRDATA <= status_reg;
                        default: begin
                        end
                    endcase
                end
            end
            status_reg[0] <= (count_reg >= compare_reg);
        end
    end
endmodule
