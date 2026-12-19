`timescale 1ns / 1ps

module spi_fsm(
//Inputs
input sys_clk,
input sys_rst_n,
input spi_en,
input start, 
input fall_en,
input rise_en,

//Outputs
output reg sclk,
output reg clk_div_en,
output reg load,
output reg latch_rx,
output reg assert_cs,
output reg deassert_cs,
output reg busy,
output reg done
    );

//State definition
localparam IDLE =2'b00;
localparam TRANSFER = 2'b01;
localparam DONE = 2'b10;

//Internal Register
reg [1:0] state;
reg [4:0] bit_count;

always @(posedge sys_clk)
if(!sys_rst_n)
begin
state <= IDLE;
bit_count <=0;
sclk <= 1;
clk_div_en <=0;
load<=0;
latch_rx<=0;
assert_cs<=0;
deassert_cs<=0;
busy<=0;
done<=0;
end

else
begin
//Default values for single-cycle pulses
load <= 0;
latch_rx <= 0;
assert_cs <= 0;
deassert_cs <= 0;
done <= 0;

case (state)

IDLE:
begin
sclk <= 1;
busy <= 0;
clk_div_en <= 0;
bit_count <= 0;
if (start && spi_en)
begin
state <= TRANSFER;
busy <= 1;
clk_div_en <= 1;
load <= 1;
assert_cs <= 1;
end
end

TRANSFER:
begin
busy <= 1;
clk_div_en <= 1;

//Falling edge of SCLK
if (fall_en)
sclk <= 0;

//Rising edge of SCLK
if (rise_en)
begin
sclk <= 1;
bit_count <= bit_count + 1;

//Check for final bit
if (bit_count == 15)
begin
latch_rx <= 1;
clk_div_en <= 0;
deassert_cs <= 1;
done <= 1;
state <= DONE;
end
end
end

DONE:
begin
sclk <= 1;
busy <= 0;
clk_div_en <= 0;
state <= IDLE;
end

default:
begin
state <= IDLE;
sclk <= 1;
busy <= 0;
clk_div_en <= 0;
bit_count <= 0;
end

endcase
end
endmodule

