`timescale 1ns / 1ps


module spi_cs_ctrl(
//Inputs
input sys_clk,
input sys_rst_n,
input assert_cs,
input deassert_cs,

//Output
output reg cs_n
    );

//Behavior
always @(posedge sys_clk)
begin
if (!sys_rst_n)
cs_n<=1;
else if (deassert_cs)
cs_n <=1;
else if (assert_cs)
cs_n <= 0; 
end
endmodule
