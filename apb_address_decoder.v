module apb_address_decoder (
    input  wire        PSEL_in,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [9:0]  PADDR,
    input  wire [31:0] PWDATA,
    input  wire [3:0]  PSTRB,
    output wire        PSEL_uart,
    output wire        PSEL_timer,
    output wire        PSEL_gpio,
    output wire        PSEL_wdt,
    input  wire [31:0] PRDATA_uart,
    input  wire [31:0] PRDATA_timer,
    input  wire [31:0] PRDATA_gpio,
    input  wire [31:0] PRDATA_wdt,
    input  wire        PREADY_uart,
    input  wire        PREADY_timer,
    input  wire        PREADY_gpio,
    input  wire        PREADY_wdt,
    input  wire        PSLVERR_uart,
    input  wire        PSLVERR_timer,
    input  wire        PSLVERR_gpio,
    input  wire        PSLVERR_wdt,
    output reg  [31:0] PRDATA,
    output reg         PREADY,
    output reg         PSLVERR
);
    assign PSEL_uart  = PSEL_in && (PADDR[9:8] == 2'b00);
    assign PSEL_timer = PSEL_in && (PADDR[9:8] == 2'b01);
    assign PSEL_gpio  = PSEL_in && (PADDR[9:8] == 2'b10);
    assign PSEL_wdt   = PSEL_in && (PADDR[9:8] == 2'b11);
    always @(*) begin
        case (PADDR[9:8])
            2'b00: begin
                PRDATA = PRDATA_uart;
                PREADY = PREADY_uart;
                PSLVERR = PSLVERR_uart;
            end
            2'b01: begin
                PRDATA = PRDATA_timer;
                PREADY = PREADY_timer;
                PSLVERR = PSLVERR_timer;
            end
            2'b10: begin
                PRDATA = PRDATA_gpio;
                PREADY = PREADY_gpio;
                PSLVERR = PSLVERR_gpio;
            end
            2'b11: begin
                PRDATA = PRDATA_wdt;
                PREADY = PREADY_wdt;
                PSLVERR = PSLVERR_wdt;
            end
            default: begin
                PRDATA = 32'hDEAD_BEEF;
                PREADY = 1'b1;
                PSLVERR = 1'b1;
            end
        endcase
    end
endmodule
