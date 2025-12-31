module COMPLETE_AHB_APB_SYSTEM #(
    parameter N = 32,
    parameter PADDR_SIZE = 10,
    parameter PDATA_SIZE = 32,
    parameter SYNC_DEPTH = 3
)(
    input wire         sys_clk,
    input wire         sys_reset_n,
    input wire  [4:0]  opcode,
    input wire  [31:0] ADDRESS,
    input wire  [N-1:0] DATA_EXTERNAL,
    output wire [31:0] DATA_OUT_TO_MAS,
    input  wire [31:0] ext_mem_data_in,
    output wire [31:0] ext_mem_addr,
    output wire [31:0] ext_mem_data_out,
    output wire        ext_mem_we,
    input  wire [31:0] cache_data_in,
    output wire [31:0] cache_addr,
    output wire [31:0] cache_data_out,
    output wire        cache_we,
    inout  wire [31:0] ahb_gpio_pins,
    output wire        uart_tx,
    input  wire        uart_rx,
    inout  wire [15:0] apb_gpio_pins,
    output wire        timer_irq,
    output wire        wdt_reset
);
    wire [31:0] DATA_FROM_MEM;
    wire [31:0] DATA_FROM_CACHE;
    wire [31:0] DATA_FROM_GPIO;
    wire [31:0] ADDR_OUT_MEM;
    wire [31:0] ADDR_OUT_CACHE;
    wire [31:0] ADDR_OUT_GPIO;
    wire [31:0] DATA_TO_MEM;
    wire [31:0] DATA_TO_CACHE;
    wire [31:0] DATA_TO_GPIO;
    wire                   PSEL_bridge;
    wire                   PENABLE;
    wire [2:0]             PPROT;
    wire                   PWRITE;
    wire [PDATA_SIZE/8-1:0] PSTRB;
    wire [PADDR_SIZE-1:0]  PADDR;
    wire [PDATA_SIZE-1:0]  PWDATA;
    wire [PDATA_SIZE-1:0]  PRDATA;
    wire                   PREADY;
    wire                   PSLVERR;
    wire PSEL_uart, PSEL_timer, PSEL_gpio, PSEL_wdt;
    wire [31:0] PRDATA_uart, PRDATA_timer, PRDATA_gpio, PRDATA_wdt;
    wire PREADY_uart, PREADY_timer, PREADY_gpio, PREADY_wdt;
    wire PSLVERR_uart, PSLVERR_timer, PSLVERR_gpio, PSLVERR_wdt;
    wire HCLK = sys_clk;
    wire HRESETn = sys_reset_n;
    wire PCLK = sys_clk;
    wire PRESETn = sys_reset_n;
    AHB_SYSTEM_WITH_APB_BRIDGE #(
        .N(N),
        .PADDR_SIZE(PADDR_SIZE),
        .PDATA_SIZE(PDATA_SIZE),
        .SYNC_DEPTH(SYNC_DEPTH)
    ) ahb_system (
        .HCLK(HCLK),
        .HRESETn(HRESETn),
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .opcode(opcode),
        .ADDRESS(ADDRESS),
        .DATA_EXTERNAL(DATA_EXTERNAL),
        .DATA_OUT_TO_MAS(DATA_OUT_TO_MAS),
        .DATA_FROM_MEM(DATA_FROM_MEM),
        .DATA_FROM_CACHE(DATA_FROM_CACHE),
        .DATA_FROM_GPIO(DATA_FROM_GPIO),
        .ADDR_OUT_MEM(ADDR_OUT_MEM),
        .ADDR_OUT_CACHE(ADDR_OUT_CACHE),
        .ADDR_OUT_GPIO(ADDR_OUT_GPIO),
        .DATA_TO_MEM(DATA_TO_MEM),
        .DATA_TO_CACHE(DATA_TO_CACHE),
        .DATA_TO_GPIO(DATA_TO_GPIO),
        .PSEL(PSEL_bridge),
        .PENABLE(PENABLE),
        .PPROT(PPROT),
        .PWRITE(PWRITE),
        .PSTRB(PSTRB),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );
    reg [31:0] mem_data_reg;
    always @(posedge HCLK) begin
        if (ADDR_OUT_MEM[31:30] == 2'b00)
            mem_data_reg <= ext_mem_data_in;
    end
    assign DATA_FROM_MEM = mem_data_reg;
    assign ext_mem_addr = ADDR_OUT_MEM;
    assign ext_mem_data_out = DATA_TO_MEM;
    assign ext_mem_we = (ADDR_OUT_MEM[31:30] == 2'b00) ? 1'b1 : 1'b0;
    reg [31:0] cache_data_reg;
    always @(posedge HCLK) begin
        if (ADDR_OUT_CACHE[31:30] == 2'b01)
            cache_data_reg <= cache_data_in;
    end
    assign DATA_FROM_CACHE = cache_data_reg;
    assign cache_addr = ADDR_OUT_CACHE;
    assign cache_data_out = DATA_TO_CACHE;
    assign cache_we = (ADDR_OUT_CACHE[31:30] == 2'b01) ? 1'b1 : 1'b0;
    reg [31:0] ahb_gpio_data_out;
    reg [31:0] ahb_gpio_direction;
    reg [31:0] ahb_gpio_data_in;
    genvar g;
    generate
        for (g = 0; g < 32; g = g + 1) begin : ahb_gpio_tri
            assign ahb_gpio_pins[g] = ahb_gpio_direction[g] ? ahb_gpio_data_out[g] : 1'bz;
        end
    endgenerate
    always @(posedge HCLK or negedge HRESETn) begin
        if (!HRESETn) begin
            ahb_gpio_data_out <= 32'b0;
            ahb_gpio_direction <= 32'b0;
            ahb_gpio_data_in <= 32'b0;
        end
        else begin
            if (ADDR_OUT_GPIO[31:30] == 2'b10) begin
                if (ADDR_OUT_GPIO[3:2] == 2'b00)
                    ahb_gpio_data_out <= DATA_TO_GPIO;
                else if (ADDR_OUT_GPIO[3:2] == 2'b01)
                    ahb_gpio_direction <= DATA_TO_GPIO;
            end
            ahb_gpio_data_in <= ahb_gpio_pins;
        end
    end
    assign DATA_FROM_GPIO = (ADDR_OUT_GPIO[3:2] == 2'b00) ? ahb_gpio_data_in :
                           (ADDR_OUT_GPIO[3:2] == 2'b01) ? ahb_gpio_direction :
                           32'hDEAD_BEEF;
    apb_address_decoder apb_decoder (
        .PSEL_in(PSEL_bridge),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PSTRB(PSTRB),
        .PSEL_uart(PSEL_uart),
        .PSEL_timer(PSEL_timer),
        .PSEL_gpio(PSEL_gpio),
        .PSEL_wdt(PSEL_wdt),
        .PRDATA_uart(PRDATA_uart),
        .PRDATA_timer(PRDATA_timer),
        .PRDATA_gpio(PRDATA_gpio),
        .PRDATA_wdt(PRDATA_wdt),
        .PREADY_uart(PREADY_uart),
        .PREADY_timer(PREADY_timer),
        .PREADY_gpio(PREADY_gpio),
        .PREADY_wdt(PREADY_wdt),
        .PSLVERR_uart(PSLVERR_uart),
        .PSLVERR_timer(PSLVERR_timer),
        .PSLVERR_gpio(PSLVERR_gpio),
        .PSLVERR_wdt(PSLVERR_wdt),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );
    apb_uart uart_peripheral (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL_uart),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR[7:0]),
        .PWDATA(PWDATA),
        .PSTRB(PSTRB),
        .PRDATA(PRDATA_uart),
        .PREADY(PREADY_uart),
        .PSLVERR(PSLVERR_uart),
        .tx(uart_tx),
        .rx(uart_rx)
    );
    apb_timer timer_peripheral (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL_timer),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR[7:0]),
        .PWDATA(PWDATA),
        .PSTRB(PSTRB),
        .PRDATA(PRDATA_timer),
        .PREADY(PREADY_timer),
        .PSLVERR(PSLVERR_timer),
        .timer_irq(timer_irq)
    );
    apb_gpio gpio_peripheral (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL_gpio),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR[7:0]),
        .PWDATA(PWDATA),
        .PSTRB(PSTRB),
        .PRDATA(PRDATA_gpio),
        .PREADY(PREADY_gpio),
        .PSLVERR(PSLVERR_gpio),
        .gpio_pins(apb_gpio_pins)
    );
    apb_watchdog wdt_peripheral (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL_wdt),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR[7:0]),
        .PWDATA(PWDATA),
        .PSTRB(PSTRB),
        .PRDATA(PRDATA_wdt),
        .PREADY(PREADY_wdt),
        .PSLVERR(PSLVERR_wdt),
        .wdt_reset(wdt_reset)
    );
endmodule
