`timescale 1ns / 1ps

module id_ex_register (
    input wire clk,
    input wire reset,
    input wire ID_EX_Flush,
    // Data inputs
    input wire [31:0] PCPlus4_in,
    input wire [31:0] ReadData1_in,
    input wire [31:0] ReadData2_in,
    input wire [31:0] SignImm_in,
    // Register addresses
    input wire [4:0] Rs_in,
    input wire [4:0] Rt_in,
    input wire [4:0] Rd_in,
    // Control inputs
    input wire RegDst_in,
    input wire ALUSrc_in,
    input wire MemtoReg_in,
    input wire RegWrite_in,
    input wire MemRead_in,
    input wire MemWrite_in,
    input wire Branch_in,
    input wire [3:0] ALUControl_in,
    // Data outputs
    output reg [31:0] PCPlus4_out,
    output reg [31:0] ReadData1_out,
    output reg [31:0] ReadData2_out,
    output reg [31:0] SignImm_out,
    // Register address outputs
    output reg [4:0] Rs_out,
    output reg [4:0] Rt_out,
    output reg [4:0] Rd_out,
    // Control outputs
    output reg RegDst_out,
    output reg ALUSrc_out,
    output reg MemtoReg_out,
    output reg RegWrite_out,
    output reg MemRead_out,
    output reg MemWrite_out,
    output reg Branch_out,
    output reg [3:0] ALUControl_out
);
    always @(posedge clk) begin
        if (reset || ID_EX_Flush) begin
            PCPlus4_out <= 0;
            ReadData1_out <= 0;
            ReadData2_out <= 0;
            SignImm_out <= 0;
            Rs_out <= 0;
            Rt_out <= 0;
            Rd_out <= 0;
            RegDst_out <= 0;
            ALUSrc_out <= 0;
            MemtoReg_out <= 0;
            RegWrite_out <= 0;
            MemRead_out <= 0;
            MemWrite_out <= 0;
            Branch_out <= 0;
            ALUControl_out <= 0;
        end
        else begin
            PCPlus4_out <= PCPlus4_in;
            ReadData1_out <= ReadData1_in;
            ReadData2_out <= ReadData2_in;
            SignImm_out <= SignImm_in;
            Rs_out <= Rs_in;
            Rt_out <= Rt_in;
            Rd_out <= Rd_in;
            RegDst_out <= RegDst_in;
            ALUSrc_out <= ALUSrc_in;
            MemtoReg_out <= MemtoReg_in;
            RegWrite_out <= RegWrite_in;
            MemRead_out <= MemRead_in;
            MemWrite_out <= MemWrite_in;
            Branch_out <= Branch_in;
            ALUControl_out <= ALUControl_in;
        end
    end
endmodule