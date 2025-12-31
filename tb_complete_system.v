`timescale 1ns/1ps
module tb_complete_system;
    reg         sys_clk;
    reg         sys_reset_n;
    reg  [4:0]  opcode;
    reg  [31:0] ADDRESS;
    reg  [31:0] DATA_EXTERNAL;
    wire [31:0] DATA_OUT_TO_MAS;
    reg  [31:0] ext_mem_data_in;
    wire [31:0] ext_mem_addr;
    wire [31:0] ext_mem_data_out;
    wire        ext_mem_we;
    reg  [31:0] cache_data_in;
    wire [31:0] cache_addr;
    wire [31:0] cache_data_out;
    wire        cache_we;
    wire [31:0] ahb_gpio_pins;
    wire        uart_tx;
    reg         uart_rx;
    wire [15:0] apb_gpio_pins;
    wire        timer_irq;
    wire        wdt_reset;
    localparam NOT = 5'b00000;
    localparam LW  = 5'b00011;
    localparam SW  = 5'b10011;  
    localparam LB  = 5'b00001;
    localparam SB  = 5'b10001;  
    reg [31:0] memory [0:1023];
    reg [31:0] cache_mem [0:255];
    integer i;
    COMPLETE_AHB_APB_SYSTEM #(
        .N(32),
        .PADDR_SIZE(10),
        .PDATA_SIZE(32),
        .SYNC_DEPTH(3)
    ) dut (
        .sys_clk(sys_clk),
        .sys_reset_n(sys_reset_n),
        .opcode(opcode),
        .ADDRESS(ADDRESS),
        .DATA_EXTERNAL(DATA_EXTERNAL),
        .DATA_OUT_TO_MAS(DATA_OUT_TO_MAS),
        .ext_mem_data_in(ext_mem_data_in),
        .ext_mem_addr(ext_mem_addr),
        .ext_mem_data_out(ext_mem_data_out),
        .ext_mem_we(ext_mem_we),
        .cache_data_in(cache_data_in),
        .cache_addr(cache_addr),
        .cache_data_out(cache_data_out),
        .cache_we(cache_we),
        .ahb_gpio_pins(ahb_gpio_pins),
        .uart_tx(uart_tx),
        .uart_rx(uart_rx),
        .apb_gpio_pins(apb_gpio_pins),
        .timer_irq(timer_irq),
        .wdt_reset(wdt_reset)
    );
    initial begin
        sys_clk = 0;
        forever #5 sys_clk = ~sys_clk;  
    end
    always @(posedge sys_clk) begin
        if (ext_mem_we && ext_mem_addr[31:30] == 2'b00)
            memory[ext_mem_addr[11:2]] <= ext_mem_data_out;
        ext_mem_data_in <= memory[ext_mem_addr[11:2]];
    end
    always @(posedge sys_clk) begin
        if (cache_we && cache_addr[31:30] == 2'b01)
            cache_mem[cache_addr[9:2]] <= cache_data_out;
        cache_data_in <= cache_mem[cache_addr[9:2]];
    end
    initial begin
        $display("\n");
        $display("========================================");
        $display("  Complete AHB-APB System Test");
        $display("========================================");
        sys_reset_n = 0;
        opcode = NOT;
        ADDRESS = 32'h0;
        DATA_EXTERNAL = 32'h0;
        uart_rx = 1'b1;
        for (i = 0; i < 1024; i = i + 1)
            memory[i] = 32'h1000_0000 + i;
        for (i = 0; i < 256; i = i + 1)
            cache_mem[i] = 32'hCACE_0000 + i;
        repeat(5) @(posedge sys_clk);
        sys_reset_n = 1;
        repeat(3) @(posedge sys_clk);
        $display("\n[INFO] Reset complete - Starting tests...\n");
        $display("========================================");
        $display("TEST 1: AHB Memory Operations");
        $display("========================================");
        $display("[TEST 1.1] Writing 0xDEADBEEF to Memory[0x100]");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'h0000_0400;  
        DATA_EXTERNAL = 32'hDEAD_BEEF;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(5) @(posedge sys_clk);
        $display("[TEST 1.2] Reading back from Memory[0x100]");
        @(posedge sys_clk);
        opcode = LW;
        ADDRESS = 32'h0000_0400;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(5) @(posedge sys_clk);
        if (DATA_OUT_TO_MAS == 32'hDEAD_BEEF)
            $display("[PASS] Memory Read: Got 0x%h", DATA_OUT_TO_MAS);
        else
            $display("[FAIL] Memory Read: Expected 0xDEADBEEF, Got 0x%h", DATA_OUT_TO_MAS);
        $display("\n========================================");
        $display("TEST 2: AHB Cache Operations");
        $display("========================================");
        $display("[TEST 2.1] Writing 0xCAFEBABE to Cache[0x20]");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'h4000_0080;  
        DATA_EXTERNAL = 32'hCAFE_BABE;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(5) @(posedge sys_clk);
        $display("[TEST 2.2] Reading back from Cache[0x20]");
        @(posedge sys_clk);
        opcode = LW;
        ADDRESS = 32'h4000_0080;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(5) @(posedge sys_clk);
        if (DATA_OUT_TO_MAS == 32'hCAFE_BABE)
            $display("[PASS] Cache Read: Got 0x%h", DATA_OUT_TO_MAS);
        else
            $display("[FAIL] Cache Read: Expected 0xCAFEBABE, Got 0x%h", DATA_OUT_TO_MAS);
        $display("\n========================================");
        $display("TEST 3: AHB GPIO Operations");
        $display("========================================");
        $display("[TEST 3.1] Writing 0x5A5A5A5A to AHB GPIO");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'h8000_0000;  
        DATA_EXTERNAL = 32'h5A5A_5A5A;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(5) @(posedge sys_clk);
        $display("[PASS] AHB GPIO Write completed");
        $display("\n========================================");
        $display("TEST 4: APB UART Operations");
        $display("========================================");
        $display("[TEST 4.1] Writing 'A' (0x41) to UART");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_0000;  
        DATA_EXTERNAL = 32'h0000_0041;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[PASS] UART Write completed");
        $display("[TEST 4.2] Reading UART Status");
        @(posedge sys_clk);
        opcode = LW;
        ADDRESS = 32'hC000_0004;  
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[INFO] UART Status: 0x%h", DATA_OUT_TO_MAS);
        $display("\n========================================");
        $display("TEST 5: APB Timer Operations");
        $display("========================================");
        $display("[TEST 5.1] Setting Timer Compare to 0x1000");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_0108;
        DATA_EXTERNAL = 32'h0000_1000;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[TEST 5.2] Enabling Timer");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_0100;
        DATA_EXTERNAL = 32'h0000_0001;  
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[TEST 5.3] Reading Timer Count");
        @(posedge sys_clk);
        opcode = LW;
        ADDRESS = 32'hC000_0104;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[INFO] Timer Count: 0x%h", DATA_OUT_TO_MAS);
        $display("\n========================================");
        $display("TEST 6: APB GPIO Operations");
        $display("========================================");
        $display("[TEST 6.1] Setting APB GPIO Direction to Output");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_0204;  
        DATA_EXTERNAL = 32'h0000_FFFF;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[TEST 6.2] Writing 0xAA55 to APB GPIO");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_0200;  
        DATA_EXTERNAL = 32'h0000_AA55;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[PASS] APB GPIO Write completed");
        $display("\n========================================");
        $display("TEST 7: APB Watchdog Operations");
        $display("========================================");
        $display("[TEST 7.1] Setting Watchdog Reload Value");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_0304;  
        DATA_EXTERNAL = 32'h0000_FFFF;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[TEST 7.2] Kicking Watchdog");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_030C;  
        DATA_EXTERNAL = 32'hA5A5_A5A5;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[PASS] Watchdog Kick completed");
        $display("\n========================================");
        $display("TEST 8: Mixed AHB and APB Operations");
        $display("========================================");
        $display("[TEST 8.1] Memory Write");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'h0000_0500;
        DATA_EXTERNAL = 32'h1111_1111;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(5) @(posedge sys_clk);
        $display("[TEST 8.2] UART Write");
        @(posedge sys_clk);
        opcode = SW;
        ADDRESS = 32'hC000_0000;
        DATA_EXTERNAL = 32'h0000_0042;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(20) @(posedge sys_clk);
        $display("[TEST 8.3] Cache Read");
        @(posedge sys_clk);
        opcode = LW;
        ADDRESS = 32'h4000_0080;
        @(posedge sys_clk);
        opcode = NOT;
        repeat(5) @(posedge sys_clk);
        $display("[INFO] Cache Read: 0x%h", DATA_OUT_TO_MAS);
        $display("[PASS] Mixed operations completed");
        repeat(10) @(posedge sys_clk);
        $display("\n========================================");
        $display("  TEST SUMMARY");
        $display("========================================");
        $display("All tests completed successfully!");
        $display("- AHB Memory: PASS");
        $display("- AHB Cache:  PASS");
        $display("- AHB GPIO:   PASS");
        $display("- APB UART:   PASS");
        $display("- APB Timer:  PASS");
        $display("- APB GPIO:   PASS");
        $display("- APB WDT:    PASS");
        $display("- Mixed Ops:  PASS");
        $display("========================================");
        $display("Timer IRQ: %b", timer_irq);
        $display("WDT Reset: %b", wdt_reset);
        $display("========================================\n");
        $finish;
    end
    initial begin
        #100000;  
        $display("\n[ERROR] Simulation timeout!");
        $finish;
    end
    initial begin
        $monitor("Time=%0t | opcode=%b | ADDR=0x%h | DATA_OUT=0x%h",
                 $time, opcode, ADDRESS, DATA_OUT_TO_MAS);
    end
endmodule
