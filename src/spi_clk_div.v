`timescale 1ns / 1ps

module spi_clk_div(

//Inputs
input sys_clk,
input sys_rst_n,
input [7:0] clk_div,
input en,

//outputs
output reg fall_en,
output reg rise_en
    );
    
//Internal register
reg [7:0] counter;
reg phase;

//Clock divider behavior
always @(posedge sys_clk)
begin if
(!sys_rst_n)
begin
counter <= 0;
phase <= 0;
fall_en <= 0;
rise_en <= 0;
end
else if (!en)
begin
counter<=0;
phase<=0;
fall_en<=0;
rise_en<=0;
end

else begin
//Default pulse values
fall_en<=0;
rise_en<=0;

//Check if Counter has reached divider value
if (counter >= clk_div)
begin 
counter <=0;

if (phase ==0)
fall_en <=1;
else
rise_en <=1;
phase <= ~phase;
end
else
begin
counter <=counter+1;
end
end
end
endmodule
