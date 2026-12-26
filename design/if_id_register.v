`timescale 1ns / 1ps

module if_id_register (
    input wire clk,
    input wire reset,
    input wire IFIDWrite,
    input wire IFIDFlush,

    input wire [31:0] PCPlus4_in,
    input wire [31:0] Instruction_in,

    output reg [31:0] PCPlus4_out,
    output reg [31:0] Instruction_out
);

    always @(posedge clk) begin

        if (reset || IFIDFlush) begin
            PCPlus4_out <= 32'b0;
            Instruction_out <= 32'b0;
        end

        else if (IFIDWrite) begin
            PCPlus4_out <= PCPlus4_in;
            Instruction_out <= Instruction_in;
        end

    end

endmodule
