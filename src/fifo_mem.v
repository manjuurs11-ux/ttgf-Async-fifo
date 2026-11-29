`timescale 1ns / 1ps
// Dual-clock FIFO storage.
// The write and read ports use independent clocks. Read data is registered.
module fifo_mem #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 4,
    parameter ADDR_WIDTH = 2
) (
    input  wire                  wr_clk,
    input  wire                  rd_clk,
    input  wire                  wr_en,
    input  wire                  rd_en,
    input  wire [ADDR_WIDTH-1:0] wr_addr,
    input  wire [ADDR_WIDTH-1:0] rd_addr,
    input  wire [DATA_WIDTH-1:0] din,
    output reg  [DATA_WIDTH-1:0] dout
);
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    always @(posedge wr_clk) begin
        if (wr_en)
            mem[wr_addr] <= din;
    end

    always @(posedge rd_clk) begin
        if (rd_en)
            dout <= mem[rd_addr];
    end
endmodule
