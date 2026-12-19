`timescale 1ns / 1ps

module spi_master(

// Inputs
input sys_clk,
input sys_rst_n,
input spi_en,
input [7:0] clk_div,
input start,
input [15:0] tx_data,
input miso,

// Outputs
output cs_n,
output sclk,
output mosi,
output [15:0] rx_data,
output busy,
output done
);

// Internal wires
wire fall_en;
wire rise_en;
wire clk_div_en;
wire load;
wire latch_rx;
wire assert_cs;
wire deassert_cs;

// Clock divider
spi_clk_div CLK_DIV (
    .sys_clk(sys_clk),
    .sys_rst_n(sys_rst_n),
    .clk_div(clk_div),
    .en(clk_div_en),
    .fall_en(fall_en),
    .rise_en(rise_en)
);

// Shift register
spi_shift_reg SHIFT_REG (
    .sys_clk(sys_clk),
    .sys_rst_n(sys_rst_n),
    .fall_en(fall_en),
    .rise_en(rise_en),
    .load(load),
    .tx_data(tx_data),
    .miso(miso),
    .latch_rx(latch_rx),
    .mosi(mosi),
    .rx_data(rx_data)
);

// Chip select controller
spi_cs_ctrl CS_CTRL (
    .sys_clk(sys_clk),
    .sys_rst_n(sys_rst_n),
    .assert_cs(assert_cs),
    .deassert_cs(deassert_cs),
    .cs_n(cs_n)
);

// Finite state machine
spi_fsm FSM (
    .sys_clk(sys_clk),
    .sys_rst_n(sys_rst_n),
    .spi_en(spi_en),
    .start(start),
    .fall_en(fall_en),
    .rise_en(rise_en),
    .sclk(sclk),
    .clk_div_en(clk_div_en),
    .load(load),
    .latch_rx(latch_rx),
    .assert_cs(assert_cs),
    .deassert_cs(deassert_cs),
    .busy(busy),
    .done(done)
);

endmodule