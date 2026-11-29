`timescale 1ns / 1ps
// Binary pointer with its corresponding Gray-code representation.
// Gray code is calculated from the NEXT binary value so both pointers
// advance on the same clock edge.
module gray_counter #(
    parameter ADDR_WIDTH = 2
) (
    input  wire                clk,
    input  wire                rst,
    input  wire                en,
    output reg  [ADDR_WIDTH:0] bin,
    output reg  [ADDR_WIDTH:0] gray
);
    wire [ADDR_WIDTH:0] bin_next;
    wire [ADDR_WIDTH:0] gray_next;

    assign bin_next  = bin + {{ADDR_WIDTH{1'b0}}, 1'b1};
    assign gray_next = (bin_next >> 1) ^ bin_next;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            bin  <= {(ADDR_WIDTH+1){1'b0}};
            gray <= {(ADDR_WIDTH+1){1'b0}};
        end else if (en) begin
            bin  <= bin_next;
            gray <= gray_next;
        end
    end
endmodule
