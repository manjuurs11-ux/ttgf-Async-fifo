`timescale 1ns / 1ps
// Asynchronous FIFO using binary local pointers and Gray-code
// pointer synchronization between independent clock domains.
// Reset inputs are active-high and may be asserted asynchronously.
module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 4,
    parameter ADDR_WIDTH = 2
) (
    input  wire                  wr_clk,
    input  wire                  rd_clk,
    input  wire                  wr_rst,
    input  wire                  rd_rst,
    input  wire                  wr_en,
    input  wire                  rd_en,
    input  wire [DATA_WIDTH-1:0] din,
    output wire [DATA_WIDTH-1:0] dout,
    output wire                  full,
    output wire                  empty
);
    wire [ADDR_WIDTH:0] wr_ptr_bin, wr_ptr_gray;
    wire [ADDR_WIDTH:0] rd_ptr_bin, rd_ptr_gray;
    wire [ADDR_WIDTH:0] rd_ptr_gray_sync;
    wire [ADDR_WIDTH:0] wr_ptr_gray_sync;

    wire wr_fire;
    wire rd_fire;

    assign wr_fire = wr_en && !full;
    assign rd_fire = rd_en && !empty;

    gray_counter #(.ADDR_WIDTH(ADDR_WIDTH)) WR_PTR (
        .clk(wr_clk), .rst(wr_rst), .en(wr_fire),
        .bin(wr_ptr_bin), .gray(wr_ptr_gray)
    );

    gray_counter #(.ADDR_WIDTH(ADDR_WIDTH)) RD_PTR (
        .clk(rd_clk), .rst(rd_rst), .en(rd_fire),
        .bin(rd_ptr_bin), .gray(rd_ptr_gray)
    );

    sync_gray #(.ADDR_WIDTH(ADDR_WIDTH)) SYNC_RD (
        .clk(wr_clk), .rst(wr_rst),
        .gray_in(rd_ptr_gray), .gray_out(rd_ptr_gray_sync)
    );

    sync_gray #(.ADDR_WIDTH(ADDR_WIDTH)) SYNC_WR (
        .clk(rd_clk), .rst(rd_rst),
        .gray_in(wr_ptr_gray), .gray_out(wr_ptr_gray_sync)
    );

    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) MEM (
        .wr_clk(wr_clk), .rd_clk(rd_clk),
        .wr_en(wr_fire), .rd_en(rd_fire),
        .wr_addr(wr_ptr_bin[ADDR_WIDTH-1:0]),
        .rd_addr(rd_ptr_bin[ADDR_WIDTH-1:0]),
        .din(din), .dout(dout)
    );

    // Empty when the local read pointer equals the synchronized write pointer.
    assign empty = (rd_ptr_gray == wr_ptr_gray_sync);

    // For a power-of-two depth, full is detected by inverting the two
    // most-significant bits of the synchronized read Gray pointer.
    // This standard slice requires ADDR_WIDTH >= 2.
    assign full = (wr_ptr_gray ==
                   {~rd_ptr_gray_sync[ADDR_WIDTH:ADDR_WIDTH-1],
                     rd_ptr_gray_sync[ADDR_WIDTH-2:0]});

endmodule
