`timescale 1ns / 1ps

module tb_spi_controller_v1_0;

reg clk;
reg reset_n;

// SPI Signals
wire sclk;
wire cs_n;
wire mosi;
reg miso;

// AXI Write Address
reg [4:0] awaddr;
reg awvalid;
wire awready;

// AXI Write Data
reg [31:0] wdata;
reg [3:0] wstrb;
reg wvalid;
wire wready;

// AXI Write Response
wire [1:0] bresp;
wire bvalid;
reg bready;

// AXI Read Address
reg [4:0] araddr;
reg arvalid;
wire arready;

// AXI Read Data
wire [31:0] rdata;
wire [1:0] rresp;
wire rvalid;
reg rready;

reg [31:0] data;
reg [15:0] miso_pattern;
integer i;
integer test_num;

// Register Addresses
localparam FPGA_REV = 5'h00;
localparam SW_RST   = 5'h04;
localparam SPI_CTRL = 5'h08;
localparam SPI_STAT = 5'h0C;
localparam SPI_TX   = 5'h10;
localparam SPI_RX   = 5'h14;
localparam CLK_DIV  = 5'h18;

// DUT
spi_controller_v1_0 DUT (
    .sclk(sclk),
    .cs_n(cs_n),
    .mosi(mosi),
    .miso(miso),

    .s00_axi_aclk(clk),
    .s00_axi_aresetn(reset_n),

    .s00_axi_awaddr(awaddr),
    .s00_axi_awprot(3'b000),
    .s00_axi_awvalid(awvalid),
    .s00_axi_awready(awready),

    .s00_axi_wdata(wdata),
    .s00_axi_wstrb(wstrb),
    .s00_axi_wvalid(wvalid),
    .s00_axi_wready(wready),

    .s00_axi_bresp(bresp),
    .s00_axi_bvalid(bvalid),
    .s00_axi_bready(bready),

    .s00_axi_araddr(araddr),
    .s00_axi_arprot(3'b000),
    .s00_axi_arvalid(arvalid),
    .s00_axi_arready(arready),

    .s00_axi_rdata(rdata),
    .s00_axi_rresp(rresp),
    .s00_axi_rvalid(rvalid),
    .s00_axi_rready(rready)
);

// 50 MHz Clock
always #10 clk = ~clk;

// AXI Write Task
task axi_write;
input [4:0] addr;
input [31:0] value;
begin
    @(negedge clk);
    awaddr = addr;
    wdata = value;
    wstrb = 4'b1111;
    awvalid = 1;
    wvalid = 1;
    bready = 1;

    @(posedge clk);
    while (!(awready && wready))
        @(posedge clk);

    @(negedge clk);
    awvalid = 0;
    wvalid = 0;

    @(posedge clk);
    while (!bvalid)
        @(posedge clk);

    @(negedge clk);
    bready = 0;
end
endtask

// AXI Read Task
task axi_read;
input [4:0] addr;
output [31:0] value;
begin
    @(negedge clk);
    araddr = addr;
    arvalid = 1;
    rready = 1;

    @(posedge clk);
    while (!arready)
        @(posedge clk);

    @(negedge clk);
    arvalid = 0;

    @(posedge clk);
    while (!rvalid)
        @(posedge clk);

    value = rdata;

    @(negedge clk);
    rready = 0;
end
endtask

// Simulated SPI Slave
always @(negedge cs_n)
begin
    for (i = 15; i >= 0; i = i - 1)
    begin
        @(negedge sclk);
        miso = miso_pattern[i];
        @(posedge sclk);
    end
end

initial begin

    clk = 0;
    reset_n = 0;
    miso = 0;

    awaddr = 0;
    awvalid = 0;
    wdata = 0;
    wstrb = 0;
    wvalid = 0;
    bready = 0;

    araddr = 0;
    arvalid = 0;
    rready = 0;

    data = 0;
    test_num = 0;
    miso_pattern = 16'h1940;

    // Hardware Reset
    #100;
    @(negedge clk);
    reset_n = 1;
    #100;

    // Test 1: FPGA Revision
    test_num = 1;
    axi_read(FPGA_REV, data);
    #100;

    // Test 2: Clock Divider
    test_num = 2;
    axi_write(CLK_DIV, 32'h06);
    axi_read(CLK_DIV, data);
    #100;

    // Test 3: Start SPI Transfer
    test_num = 3;
    axi_write(SPI_TX, 32'h0000);
    axi_write(SPI_CTRL, 32'h03);
    axi_read(SPI_STAT, data);

    // Test 4: Receive Data
    test_num = 4;
    wait(cs_n == 0);
    wait(cs_n == 1);
    #100;
    axi_read(SPI_RX, data);
    #100;

    // Test 5: SPI Disabled
    test_num = 5;
    axi_write(SPI_CTRL, 32'h00);
    axi_write(SPI_CTRL, 32'h01);
    #200;
    axi_read(SPI_STAT, data);
    #100;

    // Test 6: DONE Clear on Read
    test_num = 6;
    axi_write(SPI_CTRL, 32'h03);
    wait(cs_n == 0);
    wait(cs_n == 1);
    #100;

    axi_read(SPI_STAT, data);
    axi_read(SPI_STAT, data);
    #100;

    // Test 7: START Self-Clearing
    test_num = 7;
    axi_read(SPI_CTRL, data);
    #100;

    // Test 8: Software Reset
    test_num = 8;
    axi_write(SPI_CTRL, 32'h03);
    wait(cs_n == 0);
    wait(cs_n == 1);
    #100;

    axi_write(SW_RST, 32'h01);
    #100;

    axi_read(SPI_STAT, data);
    axi_read(SPI_RX, data);
    axi_read(CLK_DIV, data);
    axi_read(SPI_CTRL, data);
    #100;

    // Test 9: Reserved Bits
    test_num = 9;

    axi_write(SW_RST, 32'hFFFFFFFE);
    axi_read(SW_RST, data);

    axi_write(SPI_CTRL, 32'hFFFFFFFE);
    axi_read(SPI_CTRL, data);

    axi_write(SPI_STAT, 32'hFFFFFFFF);
    axi_read(SPI_STAT, data);

    axi_write(SPI_TX, 32'hFFFFFFFF);
    axi_read(SPI_TX, data);

    axi_write(SPI_RX, 32'hFFFFFFFF);
    axi_read(SPI_RX, data);

    axi_write(CLK_DIV, 32'hFFFFFF06);
    axi_read(CLK_DIV, data);

    #200;
    test_num = 10;
    $finish;

end

// Prevent infinite simulation
initial begin
    #100000;
    $finish;
end

endmodule