`timescale 1ns / 1ps

module if_stage (
    input wire clk,
    input wire reset,
    input wire PCWrite,
    input wire [31:0] NextPC,

    output wire [31:0] PC,
    output wire [31:0] Instruction,
    output wire [31:0] PCPlus4
);

    program_counter PC_REG (
        .clk(clk),
        .reset(reset),
        .PCWrite(PCWrite),
        .NextPC(NextPC),
        .PC(PC)
    );

    instruction_memory IMEM (
        .PC(PC),
        .Instruction(Instruction)
    );

    assign PCPlus4 = PC + 32'd4;

endmodule
