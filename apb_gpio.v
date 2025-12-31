module apb_gpio (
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
    inout  wire [15:0] gpio_pins
);
    localparam GPIO_DATA = 8'h00;
    localparam GPIO_DIR  = 8'h04;
    localparam GPIO_IE   = 8'h08;
    localparam GPIO_IFG  = 8'h0C;
    reg [15:0] data_out;
    reg [15:0] direction;
    reg [15:0] input_enable;
    reg [15:0] data_in;
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : gpio_tri
            assign gpio_pins[i] = direction[i] ? data_out[i] : 1'bz;
        end
    endgenerate
    always @(posedge PCLK) begin
        data_in <= gpio_pins;
    end
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PRDATA <= 32'b0;
            PREADY <= 1'b1;
            PSLVERR <= 1'b0;
            data_out <= 16'h0000;
            direction <= 16'h0000;
            input_enable <= 16'hFFFF;
        end
        else begin
            if (PSEL && PENABLE && PREADY) begin
                if (PWRITE) begin
                    case (PADDR)
                        GPIO_DATA: data_out <= PWDATA[15:0];
                        GPIO_DIR:  direction <= PWDATA[15:0];
                        GPIO_IE:   input_enable <= PWDATA[15:0];
                        default:   PSLVERR <= 1'b1;
                    endcase
                end
                else begin
                    case (PADDR)
                        GPIO_DATA: PRDATA <= {16'b0, data_in};
                        GPIO_DIR:  PRDATA <= {16'b0, direction};
                        GPIO_IE:   PRDATA <= {16'b0, input_enable};
                        default: begin
                            PSLVERR <= 1'b1;
                        end
                    endcase
                end
            end
        end
    end
endmodule
