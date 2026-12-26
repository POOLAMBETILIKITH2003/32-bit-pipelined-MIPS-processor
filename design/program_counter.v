`timescale 1ns / 1ps
module program_counter (
    input wire clk,
    input wire reset,
    input wire PCWrite,
    input wire [31:0] NextPC,
    output reg [31:0] PC
);
    always @(posedge clk) begin
        if (reset)
            PC <= 32'b0;
        else if (PCWrite)
            PC <= NextPC;
    end
endmodule