/* Copyright (c) 2026 Async FIFO project
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_async_fifo (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    // External pin protocol:
    // ui_in[0] = write clock; ui_in[1] = read clock
    // ui_in[2] = write reset (active-high); ui_in[3] = read reset (active-high)
    // ui_in[4] = write enable; ui_in[5] = read enable
    // FIFO write data = {ui_in[7:6], uio_in[5:0]}
    // uo_out[7:0] = registered FIFO read data
    // uio_out[7] = full; uio_out[6] = empty; uio_oe[7:6] = 1 (outputs)

    wire [7:0] fifo_din;
    wire [7:0] fifo_dout;
    wire fifo_full, fifo_empty;

    assign fifo_din = {ui_in[7:6], uio_in[5:0]};
    assign uo_out = fifo_dout;
    assign uio_out = {fifo_full, fifo_empty, 6'b0};
    assign uio_oe = 8'b1100_0000;

    async_fifo #(.DATA_WIDTH(8), .DEPTH(4), .ADDR_WIDTH(2)) fifo_inst (
        .wr_clk(ui_in[0]),
        .rd_clk(ui_in[1]),
        .wr_rst(ui_in[2]),
        .rd_rst(ui_in[3]),
        .wr_en(ui_in[4]),
        .rd_en(ui_in[5]),
        .din(fifo_din),
        .dout(fifo_dout),
        .full(fifo_full),
        .empty(fifo_empty)
    );

    // Native TT clock/enable/reset are not used; the FIFO has two pin-driven clocks.
    wire _unused = &{ena, clk, rst_n, uio_in[7:6], 1'b0};
endmodule
`default_nettype wire
