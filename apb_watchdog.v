module apb_watchdog (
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
    output reg         wdt_reset
);
    localparam WDT_CTRL    = 8'h00;
    localparam WDT_RELOAD  = 8'h04;
    localparam WDT_COUNT   = 8'h08;
    localparam WDT_KEY     = 8'h0C;
    localparam WDT_KICK_VALUE = 32'hA5A5_A5A5;
    reg [31:0] control_reg;
    reg [31:0] reload_reg;
    reg [31:0] count_reg;
    wire wdt_enable = control_reg[0];
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            count_reg <= 32'hFFFF_FFFF;
            wdt_reset <= 1'b0;
        end
        else begin
            if (wdt_enable) begin
                if (count_reg == 0) begin
                    wdt_reset <= 1'b1;
                    count_reg <= reload_reg;
                end
                else begin
                    count_reg <= count_reg - 1;
                    wdt_reset <= 1'b0;
                end
            end
        end
    end
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PRDATA <= 32'b0;
            PREADY <= 1'b1;
            PSLVERR <= 1'b0;
            control_reg <= 32'b0;
            reload_reg <= 32'h0000_FFFF;
        end
        else begin
            if (PSEL && PENABLE && PREADY) begin
                if (PWRITE) begin
                    case (PADDR)
                        WDT_CTRL:   control_reg <= PWDATA;
                        WDT_RELOAD: reload_reg <= PWDATA;
                        WDT_KEY: begin
                            if (PWDATA == WDT_KICK_VALUE) begin
                                count_reg <= reload_reg;
                            end
                        end
                        default: PSLVERR <= 1'b1;
                    endcase
                end
                else begin
                    case (PADDR)
                        WDT_CTRL:   PRDATA <= control_reg;
                        WDT_RELOAD: PRDATA <= reload_reg;
                        WDT_COUNT:  PRDATA <= count_reg;
                        default: begin
                            PRDATA <= 32'hDEAD_C0DE;
                            PSLVERR <= 1'b1;
                        end
                    endcase
                end
            end
        end
    end
endmodule
