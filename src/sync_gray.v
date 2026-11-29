`timescale 1ns / 1ps
// Two-flop synchronizer for a Gray-coded FIFO pointer.
// Reset is active-high, matching the original project interface.
module sync_gray #(
    parameter ADDR_WIDTH = 2
) (
    input  wire                clk,
    input  wire                rst,
    input  wire [ADDR_WIDTH:0] gray_in,
    output reg  [ADDR_WIDTH:0] gray_out
);
    (* ASYNC_REG = "TRUE" *) reg [ADDR_WIDTH:0] gray_ff;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            gray_ff  <= {(ADDR_WIDTH+1){1'b0}};
            gray_out <= {(ADDR_WIDTH+1){1'b0}};
        end else begin
            gray_ff  <= gray_in;
            gray_out <= gray_ff;
        end
    end
endmodule
