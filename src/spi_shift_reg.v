`timescale 1ns / 1ps


module spi_shift_reg(

//Inputs
input sys_clk,
input sys_rst_n,
input fall_en,
input rise_en,
input load,
input [15:0] tx_data,
input miso,
input latch_rx,

//outputs
output reg mosi,
output reg [15:0] rx_data
);
//Internal registers
reg [15:0] tx_shift;
reg [15:0] rx_shift;

always @(posedge sys_clk)
begin
if (!sys_rst_n)
begin
tx_shift <= 0;
rx_shift <= 0;
mosi <= 0;
rx_data <= 0;
end

//behavior
else begin

//data loaded in
if (load)
tx_shift <= tx_data;

//Data transmitted on fallng edge
else if (fall_en)
begin
mosi <= tx_shift[15];
tx_shift<= {tx_shift [14:0], 1'b0};
end

//Recieve data on the rising edge
if (rise_en)
rx_shift <= {rx_shift[14:0], miso};

//Latch recieved data
if (latch_rx)
rx_data <= rx_shift;
end
end
endmodule


