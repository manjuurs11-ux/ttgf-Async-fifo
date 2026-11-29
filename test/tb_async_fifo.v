`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.12.2025 11:46:55
// Design Name: 
// Module Name: tb_async_fifo
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps

module tb_async_fifo;

    // Parameters
    parameter DATA_WIDTH = 8;
    parameter DEPTH = 4;
    parameter ADDR_WIDTH = 2;

    // Signals
    reg  wr_clk;
    reg  rd_clk;
    reg  wr_rst;
    reg  rd_rst;
    reg  wr_en;
    reg  rd_en;
    reg  [DATA_WIDTH-1:0] din;
    wire [DATA_WIDTH-1:0] dout;
    wire full;
    wire empty;

    // Instantiate DUT (Device Under Test)
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) DUT (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .wr_rst(wr_rst),
        .rd_rst(rd_rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // Write clock: 10 ns period
    always #5 wr_clk = ~wr_clk;

    // Read clock: 14 ns period (asynchronous)
    always #7 rd_clk = ~rd_clk;

    // Test sequence
    initial begin
        // Initial values
        wr_clk = 0;
        rd_clk = 0;
        wr_rst = 1;
        rd_rst = 1;
        wr_en  = 0;
        rd_en  = 0;
        din    = 0;

        // Release resets
        #20;
        wr_rst = 0;
        rd_rst = 0;

        // -----------------------------
        // WRITE 4 VALUES (FIFO DEPTH = 4)
        // -----------------------------
        #10;
        wr_en = 1;

        din = 8'hA1; #10;
        din = 8'hA2; #10;
        din = 8'hA3; #10;
        din = 8'hA4; #10;

        wr_en = 0;

        // Wait
        #30;

        // -----------------------------
        // READ 4 VALUES
        // -----------------------------
        rd_en = 1;
        #80;
        rd_en = 0;

        // Wait
        #40;

        // -----------------------------
        // WRITE AGAIN (CHECK CIRCULAR)
        // -----------------------------
        wr_en = 1;
        din = 8'hB1; #10;
        din = 8'hB2; #10;
        wr_en = 0;

        #30;

        // -----------------------------
        // READ AGAIN
        // -----------------------------
        rd_en = 1;
        #40;
        rd_en = 0;

        // End simulation
        #50;
        $stop;
    end

endmodule

