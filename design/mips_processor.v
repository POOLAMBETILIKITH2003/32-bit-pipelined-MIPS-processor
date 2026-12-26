`timescale 1ns / 1ps

// ============================================================
// INSTRUCTION MEMORY
// ============================================================

module mips_instruction_memory (
    input wire [31:0] PC,
    output wire [31:0] Instruction
);

    reg [31:0] memory [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'h00000000;

        memory[0]  = 32'h2001000A; // ADDI R1,R0,10
        memory[1]  = 32'h20020014; // ADDI R2,R0,20
        memory[2]  = 32'h00221820; // ADD  R3,R1,R2
        memory[3]  = 32'h00612022; // SUB  R4,R3,R1
        memory[4]  = 32'hAC040000; // SW   R4,0(R0)
        memory[5]  = 32'h8C050000; // LW   R5,0(R0)
        memory[6]  = 32'h00A23020; // ADD  R6,R5,R2
        memory[7]  = 32'h20070001; // ADDI R7,R0,1
        memory[8]  = 32'h20080001; // ADDI R8,R0,1
        memory[9]  = 32'h10E80001; // BEQ  R7,R8,1
        memory[10] = 32'h20090063; // ADDI R9,R0,99 (skip)
        memory[11] = 32'h2009002A; // ADDI R9,R0,42
    end

    assign Instruction = memory[PC[9:2]];

endmodule


// ============================================================
// HAZARD DETECTION UNIT
// ============================================================

module hazard_detection_unit (
    input wire ID_EX_MemRead,
    input wire [4:0] ID_EX_Rt,
    input wire [31:0] IF_ID_Instruction,

    output reg PCWrite,
    output reg IFIDWrite,
    output reg ID_EX_Flush
);

    wire [5:0] opcode;
    wire [4:0] IF_ID_Rs;
    wire [4:0] IF_ID_Rt;
    reg UsesRt;

    assign opcode = IF_ID_Instruction[31:26];
    assign IF_ID_Rs = IF_ID_Instruction[25:21];
    assign IF_ID_Rt = IF_ID_Instruction[20:16];

    always @(*) begin
        UsesRt = (opcode == 6'b000000) ||
                 (opcode == 6'h2B) ||
                 (opcode == 6'h04);

        PCWrite = 1'b1;
        IFIDWrite = 1'b1;
        ID_EX_Flush = 1'b0;

        if (ID_EX_MemRead &&
            (ID_EX_Rt != 0) &&
            ((ID_EX_Rt == IF_ID_Rs) ||
             (UsesRt && ID_EX_Rt == IF_ID_Rt))) begin

            PCWrite = 1'b0;
            IFIDWrite = 1'b0;
            ID_EX_Flush = 1'b1;
        end
    end

endmodule


// ============================================================
// EX/MEM PIPELINE REGISTER
// ============================================================

module ex_mem_register (
    input wire clk,
    input wire reset,

    input wire [31:0] ALUResult_in,
    input wire [31:0] WriteData_in,
    input wire [4:0] WriteReg_in,

    input wire RegWrite_in,
    input wire MemRead_in,
    input wire MemWrite_in,
    input wire MemtoReg_in,

    output reg [31:0] ALUResult_out,
    output reg [31:0] WriteData_out,
    output reg [4:0] WriteReg_out,

    output reg RegWrite_out,
    output reg MemRead_out,
    output reg MemWrite_out,
    output reg MemtoReg_out
);

    always @(posedge clk) begin
        if (reset) begin
            ALUResult_out <= 0;
            WriteData_out <= 0;
            WriteReg_out <= 0;
            RegWrite_out <= 0;
            MemRead_out <= 0;
            MemWrite_out <= 0;
            MemtoReg_out <= 0;
        end
        else begin
            ALUResult_out <= ALUResult_in;
            WriteData_out <= WriteData_in;
            WriteReg_out <= WriteReg_in;
            RegWrite_out <= RegWrite_in;
            MemRead_out <= MemRead_in;
            MemWrite_out <= MemWrite_in;
            MemtoReg_out <= MemtoReg_in;
        end
    end

endmodule


// ============================================================
// MEM/WB PIPELINE REGISTER
// ============================================================

module mem_wb_register (
    input wire clk,
    input wire reset,

    input wire [31:0] ReadData_in,
    input wire [31:0] ALUResult_in,
    input wire [4:0] WriteReg_in,

    input wire RegWrite_in,
    input wire MemtoReg_in,

    output reg [31:0] ReadData_out,
    output reg [31:0] ALUResult_out,
    output reg [4:0] WriteReg_out,

    output reg RegWrite_out,
    output reg MemtoReg_out
);

    always @(posedge clk) begin
        if (reset) begin
            ReadData_out <= 0;
            ALUResult_out <= 0;
            WriteReg_out <= 0;
            RegWrite_out <= 0;
            MemtoReg_out <= 0;
        end
        else begin
            ReadData_out <= ReadData_in;
            ALUResult_out <= ALUResult_in;
            WriteReg_out <= WriteReg_in;
            RegWrite_out <= RegWrite_in;
            MemtoReg_out <= MemtoReg_in;
        end
    end

endmodule


// ============================================================
// TOP-LEVEL MIPS PROCESSOR
// ============================================================

module mips_processor (
    input wire clk,
    input wire reset,

    output wire debug_WB_RegWrite,
    output wire [4:0] debug_WB_WriteReg,
    output wire [31:0] debug_WB_WriteData,

    output wire debug_MemWrite,
    output wire [31:0] debug_MemAddress,
    output wire [31:0] debug_MemWriteData
);

    // ---------------- IF STAGE ----------------

    reg [31:0] PC;
    wire [31:0] IF_Instruction;
    wire [31:0] IF_PCPlus4;
    wire [31:0] NextPC;

    wire PCWrite;
    wire IFIDWrite;
    wire HazardFlush;

    wire BranchTaken;
    wire [31:0] BranchTarget;

    assign IF_PCPlus4 = PC + 32'd4;
    assign NextPC = BranchTaken ? BranchTarget : IF_PCPlus4;

    mips_instruction_memory IMEM (
        .PC(PC),
        .Instruction(IF_Instruction)
    );

    always @(posedge clk) begin
        if (reset)
            PC <= 0;
        else if (PCWrite || BranchTaken)
            PC <= NextPC;
    end


    // ---------------- IF/ID REGISTER ----------------

    wire [31:0] IF_ID_PCPlus4;
    wire [31:0] IF_ID_Instruction;

    if_id_register IF_ID (
        .clk(clk),
        .reset(reset),
        .IFIDWrite(IFIDWrite),
        .IFIDFlush(BranchTaken),
        .PCPlus4_in(IF_PCPlus4),
        .Instruction_in(IF_Instruction),
        .PCPlus4_out(IF_ID_PCPlus4),
        .Instruction_out(IF_ID_Instruction)
    );


    // ---------------- ID STAGE ----------------

    wire [31:0] ID_ReadData1;
    wire [31:0] ID_ReadData2;
    wire [31:0] ID_SignImm;

    wire [4:0] ID_Rs;
    wire [4:0] ID_Rt;
    wire [4:0] ID_Rd;

    wire ID_RegDst;
    wire ID_ALUSrc;
    wire ID_MemtoReg;
    wire ID_RegWrite;
    wire ID_MemRead;
    wire ID_MemWrite;
    wire ID_Branch;
    wire [3:0] ID_ALUControl;

    wire [31:0] WB_WriteData;
    wire [4:0] WB_WriteReg;
    wire WB_RegWrite;

    id_stage ID_STAGE (
        .clk(clk),
        .Instruction(IF_ID_Instruction),
        .WB_RegWrite(WB_RegWrite),
        .WB_WriteReg(WB_WriteReg),
        .WB_WriteData(WB_WriteData),
        .ReadData1(ID_ReadData1),
        .ReadData2(ID_ReadData2),
        .Rs(ID_Rs),
        .Rt(ID_Rt),
        .Rd(ID_Rd),
        .SignImm(ID_SignImm),
        .RegDst(ID_RegDst),
        .ALUSrc(ID_ALUSrc),
        .MemtoReg(ID_MemtoReg),
        .RegWrite(ID_RegWrite),
        .MemRead(ID_MemRead),
        .MemWrite(ID_MemWrite),
        .Branch(ID_Branch),
        .ALUControl(ID_ALUControl)
    );


    // ---------------- HAZARD DETECTION ----------------

    wire ID_EX_MemRead;
    wire [4:0] ID_EX_Rt;

    hazard_detection_unit HAZARD (
        .ID_EX_MemRead(ID_EX_MemRead),
        .ID_EX_Rt(ID_EX_Rt),
        .IF_ID_Instruction(IF_ID_Instruction),
        .PCWrite(PCWrite),
        .IFIDWrite(IFIDWrite),
        .ID_EX_Flush(HazardFlush)
    );


    // ---------------- ID/EX REGISTER ----------------

    wire [31:0] ID_EX_PCPlus4;
    wire [31:0] ID_EX_ReadData1;
    wire [31:0] ID_EX_ReadData2;
    wire [31:0] ID_EX_SignImm;

    wire [4:0] ID_EX_Rs;
    wire [4:0] ID_EX_Rd;

    wire ID_EX_RegDst;
    wire ID_EX_ALUSrc;
    wire ID_EX_MemtoReg;
    wire ID_EX_RegWrite;
    wire ID_EX_MemWrite;
    wire ID_EX_Branch;
    wire [3:0] ID_EX_ALUControl;

    wire ControlEnable;
    assign ControlEnable = !HazardFlush;

    // Writeback bypass into ID stage
    wire [31:0] ID_ReadData1_Bypass;
    wire [31:0] ID_ReadData2_Bypass;

    assign ID_ReadData1_Bypass =
        (WB_RegWrite && WB_WriteReg != 0 &&
         WB_WriteReg == ID_Rs) ? WB_WriteData : ID_ReadData1;

    assign ID_ReadData2_Bypass =
        (WB_RegWrite && WB_WriteReg != 0 &&
         WB_WriteReg == ID_Rt) ? WB_WriteData : ID_ReadData2;

    id_ex_register ID_EX (
        .clk(clk),
        .reset(reset),
        .ID_EX_Flush(BranchTaken),

        .PCPlus4_in(IF_ID_PCPlus4),
        .ReadData1_in(ID_ReadData1_Bypass),
        .ReadData2_in(ID_ReadData2_Bypass),
        .SignImm_in(ID_SignImm),

        .Rs_in(ID_Rs),
        .Rt_in(ID_Rt),
        .Rd_in(ID_Rd),

        .RegDst_in(ID_RegDst && ControlEnable),
        .ALUSrc_in(ID_ALUSrc && ControlEnable),
        .MemtoReg_in(ID_MemtoReg && ControlEnable),
        .RegWrite_in(ID_RegWrite && ControlEnable),
        .MemRead_in(ID_MemRead && ControlEnable),
        .MemWrite_in(ID_MemWrite && ControlEnable),
        .Branch_in(ID_Branch && ControlEnable),
        .ALUControl_in(ID_ALUControl),

        .PCPlus4_out(ID_EX_PCPlus4),
        .ReadData1_out(ID_EX_ReadData1),
        .ReadData2_out(ID_EX_ReadData2),
        .SignImm_out(ID_EX_SignImm),

        .Rs_out(ID_EX_Rs),
        .Rt_out(ID_EX_Rt),
        .Rd_out(ID_EX_Rd),

        .RegDst_out(ID_EX_RegDst),
        .ALUSrc_out(ID_EX_ALUSrc),
        .MemtoReg_out(ID_EX_MemtoReg),
        .RegWrite_out(ID_EX_RegWrite),
        .MemRead_out(ID_EX_MemRead),
        .MemWrite_out(ID_EX_MemWrite),
        .Branch_out(ID_EX_Branch),
        .ALUControl_out(ID_EX_ALUControl)
    );


    // ---------------- FORWARDING UNIT ----------------

    wire [1:0] ForwardA;
    wire [1:0] ForwardB;

    wire EX_MEM_RegWrite;
    wire [4:0] EX_MEM_WriteReg;
    wire [31:0] EX_MEM_ALUResult;

    wire [31:0] ForwardedA;
    wire [31:0] ForwardedB;

    forwarding_unit FORWARDING (
        .ID_EX_Rs(ID_EX_Rs),
        .ID_EX_Rt(ID_EX_Rt),
        .EX_MEM_RegWrite(EX_MEM_RegWrite),
        .EX_MEM_Rd(EX_MEM_WriteReg),
        .MEM_WB_RegWrite(WB_RegWrite),
        .MEM_WB_Rd(WB_WriteReg),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
    );

    assign ForwardedA =
        (ForwardA == 2'b10) ? EX_MEM_ALUResult :
        (ForwardA == 2'b01) ? WB_WriteData :
                              ID_EX_ReadData1;

    assign ForwardedB =
        (ForwardB == 2'b10) ? EX_MEM_ALUResult :
        (ForwardB == 2'b01) ? WB_WriteData :
                              ID_EX_ReadData2;


    // ---------------- EX STAGE ----------------

    wire [31:0] ALU_InputB;
    wire [31:0] EX_ALUResult;
    wire EX_Zero;
    wire [4:0] EX_WriteReg;

    assign ALU_InputB =
        ID_EX_ALUSrc ? ID_EX_SignImm : ForwardedB;

    alu ALU (
        .A(ForwardedA),
        .B(ALU_InputB),
        .ALU_Control(ID_EX_ALUControl),
        .Result(EX_ALUResult),
        .Zero(EX_Zero)
    );

    assign EX_WriteReg =
        ID_EX_RegDst ? ID_EX_Rd : ID_EX_Rt;

    assign BranchTarget =
        ID_EX_PCPlus4 + (ID_EX_SignImm << 2);

    assign BranchTaken =
        ID_EX_Branch && EX_Zero;


    // ---------------- EX/MEM REGISTER ----------------

    wire [31:0] EX_MEM_WriteData;
    wire EX_MEM_MemRead;
    wire EX_MEM_MemWrite;
    wire EX_MEM_MemtoReg;

    ex_mem_register EX_MEM (
        .clk(clk),
        .reset(reset),
        .ALUResult_in(EX_ALUResult),
        .WriteData_in(ForwardedB),
        .WriteReg_in(EX_WriteReg),
        .RegWrite_in(ID_EX_RegWrite),
        .MemRead_in(ID_EX_MemRead),
        .MemWrite_in(ID_EX_MemWrite),
        .MemtoReg_in(ID_EX_MemtoReg),
        .ALUResult_out(EX_MEM_ALUResult),
        .WriteData_out(EX_MEM_WriteData),
        .WriteReg_out(EX_MEM_WriteReg),
        .RegWrite_out(EX_MEM_RegWrite),
        .MemRead_out(EX_MEM_MemRead),
        .MemWrite_out(EX_MEM_MemWrite),
        .MemtoReg_out(EX_MEM_MemtoReg)
    );


    // ---------------- MEM STAGE ----------------

    wire [31:0] MEM_ReadData;

    data_memory DMEM (
        .clk(clk),
        .MemRead(EX_MEM_MemRead),
        .MemWrite(EX_MEM_MemWrite),
        .Address(EX_MEM_ALUResult),
        .WriteData(EX_MEM_WriteData),
        .ReadData(MEM_ReadData)
    );


    // ---------------- MEM/WB REGISTER ----------------

    wire [31:0] MEM_WB_ReadData;
    wire [31:0] MEM_WB_ALUResult;
    wire [4:0] MEM_WB_WriteReg;
    wire MEM_WB_RegWrite;
    wire MEM_WB_MemtoReg;

    mem_wb_register MEM_WB (
        .clk(clk),
        .reset(reset),
        .ReadData_in(MEM_ReadData),
        .ALUResult_in(EX_MEM_ALUResult),
        .WriteReg_in(EX_MEM_WriteReg),
        .RegWrite_in(EX_MEM_RegWrite),
        .MemtoReg_in(EX_MEM_MemtoReg),
        .ReadData_out(MEM_WB_ReadData),
        .ALUResult_out(MEM_WB_ALUResult),
        .WriteReg_out(MEM_WB_WriteReg),
        .RegWrite_out(MEM_WB_RegWrite),
        .MemtoReg_out(MEM_WB_MemtoReg)
    );


    // ---------------- WB STAGE ----------------

    assign WB_WriteData =
        MEM_WB_MemtoReg ? MEM_WB_ReadData : MEM_WB_ALUResult;

    assign WB_WriteReg = MEM_WB_WriteReg;
    assign WB_RegWrite = MEM_WB_RegWrite;


    // ---------------- DEBUG OUTPUTS ----------------

    assign debug_WB_RegWrite = WB_RegWrite;
    assign debug_WB_WriteReg = WB_WriteReg;
    assign debug_WB_WriteData = WB_WriteData;

    assign debug_MemWrite = EX_MEM_MemWrite;
    assign debug_MemAddress = EX_MEM_ALUResult;
    assign debug_MemWriteData = EX_MEM_WriteData;

endmodule
