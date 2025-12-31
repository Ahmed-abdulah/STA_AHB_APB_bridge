module apb_uart (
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
    output wire        tx,
    input  wire        rx
);
    localparam UART_DATA   = 8'h00;
    localparam UART_STATUS = 8'h04;
    localparam UART_CTRL   = 8'h08;
    localparam UART_BAUD   = 8'h0C;
    reg [7:0]  tx_data;
    reg [7:0]  rx_data;
    reg [31:0] status_reg;
    reg [31:0] control_reg;
    reg [31:0] baud_reg;
    assign tx = tx_data[0];
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PRDATA <= 32'b0;
            PREADY <= 1'b1;
            PSLVERR <= 1'b0;
            tx_data <= 8'h00;
            rx_data <= 8'h00;
            status_reg <= 32'h0000_0001;
            control_reg <= 32'h0000_0000;
            baud_reg <= 32'd9600;
        end
        else begin
            if (PSEL && PENABLE && PREADY) begin
                if (PWRITE) begin
                    case (PADDR)
                        UART_DATA: begin
                            tx_data <= PWDATA[7:0];
                            status_reg[0] <= 1'b0;
                        end
                        UART_CTRL:   control_reg <= PWDATA;
                        UART_BAUD:   baud_reg <= PWDATA;
                        default:     PSLVERR <= 1'b1;
                    endcase
                end
                else begin
                    case (PADDR)
                        UART_DATA:   PRDATA <= {24'b0, rx_data};
                        UART_STATUS: PRDATA <= status_reg;
                        UART_CTRL:   PRDATA <= control_reg;
                        UART_BAUD:   PRDATA <= baud_reg;
                        default: begin
                            PRDATA <= 32'hDEAD_BEEF;
                            PSLVERR <= 1'b1;
                        end
                    endcase
                end
            end
            if (!status_reg[0]) status_reg[0] <= 1'b1;
        end
    end
endmodule
