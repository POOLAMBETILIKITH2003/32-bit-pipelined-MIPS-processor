`timescale 1ns / 1ps

module id_stage (

    input wire clk,

    input wire [31:0] Instruction,

    // Write-back interface
    input wire WB_RegWrite,
    input wire [4:0] WB_WriteReg,
    input wire [31:0] WB_WriteData,

    // Register values
    output wire [31:0] ReadData1,
    output wire [31:0] ReadData2,

    // Instruction fields
    output wire [4:0] Rs,
    output wire [4:0] Rt,
    output wire [4:0] Rd,

    output wire [31:0] SignImm,

    // Control signals
    output wire RegDst,
    output wire ALUSrc,
    output wire MemtoReg,
    output wire RegWrite,
    output wire MemRead,
    output wire MemWrite,
    output wire Branch,
    output wire [3:0] ALUControl

);

    wire [5:0] opcode;
    wire [5:0] funct;

    assign opcode = Instruction[31:26];
    assign Rs = Instruction[25:21];
    assign Rt = Instruction[20:16];
    assign Rd = Instruction[15:11];
    assign funct = Instruction[5:0];

    assign SignImm = {
        {16{Instruction[15]}},
        Instruction[15:0]
    };

    // Register File
    register_file RF (
        .clk(clk),
        .RegWrite(WB_RegWrite),
        .ReadReg1(Rs),
        .ReadReg2(Rt),
        .WriteReg(WB_WriteReg),
        .WriteData(WB_WriteData),
        .ReadData1(ReadData1),
        .ReadData2(ReadData2)
    );

    // Control Unit
    control_unit CU (
        .opcode(opcode),
        .funct(funct),

        .RegDst(RegDst),
        .ALUSrc(ALUSrc),
        .MemtoReg(MemtoReg),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .Branch(Branch),
        .ALUControl(ALUControl)
    );

endmodule
