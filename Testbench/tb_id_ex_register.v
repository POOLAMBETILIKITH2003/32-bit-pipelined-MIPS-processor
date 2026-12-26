`timescale 1ns / 1ps
module tb_id_ex_register;
    reg clk, reset, ID_EX_Flush;
    reg [31:0] PCPlus4_in;
    reg [31:0] ReadData1_in, ReadData2_in, SignImm_in;
    reg [4:0] Rs_in, Rt_in, Rd_in;
    reg RegDst_in, ALUSrc_in, MemtoReg_in;
    reg RegWrite_in, MemRead_in, MemWrite_in, Branch_in;
    reg [3:0] ALUControl_in;
    wire [31:0] PCPlus4_out;
    wire [31:0] ReadData1_out, ReadData2_out, SignImm_out;
    wire [4:0] Rs_out, Rt_out, Rd_out;
    wire RegDst_out, ALUSrc_out, MemtoReg_out;
    wire RegWrite_out, MemRead_out, MemWrite_out, Branch_out;
    wire [3:0] ALUControl_out;
    id_ex_register uut (
        .clk(clk),
        .reset(reset),
        .ID_EX_Flush(ID_EX_Flush),
        .PCPlus4_in(PCPlus4_in),
        .ReadData1_in(ReadData1_in),
        .ReadData2_in(ReadData2_in),
        .SignImm_in(SignImm_in),
        .Rs_in(Rs_in),
        .Rt_in(Rt_in),
        .Rd_in(Rd_in),
        .RegDst_in(RegDst_in),
        .ALUSrc_in(ALUSrc_in),
        .MemtoReg_in(MemtoReg_in),
        .RegWrite_in(RegWrite_in),
        .MemRead_in(MemRead_in),
        .MemWrite_in(MemWrite_in),
        .Branch_in(Branch_in),
        .ALUControl_in(ALUControl_in),
        .PCPlus4_out(PCPlus4_out),
        .ReadData1_out(ReadData1_out),
        .ReadData2_out(ReadData2_out),
        .SignImm_out(SignImm_out),
        .Rs_out(Rs_out),
        .Rt_out(Rt_out),
        .Rd_out(Rd_out),
        .RegDst_out(RegDst_out),
        .ALUSrc_out(ALUSrc_out),
        .MemtoReg_out(MemtoReg_out),
        .RegWrite_out(RegWrite_out),
        .MemRead_out(MemRead_out),
        .MemWrite_out(MemWrite_out),
        .Branch_out(Branch_out),
        .ALUControl_out(ALUControl_out)
    );
    always #5 clk = ~clk;
    initial begin
        clk = 0;
        reset = 1;
        ID_EX_Flush = 0;
        PCPlus4_in = 0;
        ReadData1_in = 0;
        ReadData2_in = 0;
        SignImm_in = 0;
        Rs_in = 0;
        Rt_in = 0;
        Rd_in = 0;
        RegDst_in = 0;
        ALUSrc_in = 0;
        MemtoReg_in = 0;
        RegWrite_in = 0;
        MemRead_in = 0;
        MemWrite_in = 0;
        Branch_in = 0;
        ALUControl_in = 0;
        // Test 1: Reset
        #10;
        reset = 0;
        // Test 2: Normal transfer
        PCPlus4_in = 32'd100;
        ReadData1_in = 32'd10;
        ReadData2_in = 32'd20;
        SignImm_in = 32'd5;
        Rs_in = 5'd1;
        Rt_in = 5'd2;
        Rd_in = 5'd3;
        RegDst_in = 1;
        ALUSrc_in = 0;
        MemtoReg_in = 0;
        RegWrite_in = 1;
        MemRead_in = 0;
        MemWrite_in = 0;
        Branch_in = 0;
        ALUControl_in = 4'b0010;
        #10;
        if (PCPlus4_out == 100 &&
            ReadData1_out == 10 &&
            ReadData2_out == 20 &&
            SignImm_out == 5 &&
            Rs_out == 1 && Rt_out == 2 && Rd_out == 3 &&
            RegDst_out == 1 && RegWrite_out == 1 &&
            ALUControl_out == 4'b0010)
            $display("TEST 1 PASS: Data and control transfer");
        else
            $display("TEST 1 FAIL");
        // Test 3: Flush
        ID_EX_Flush = 1;
        #10;
        if (PCPlus4_out == 0 &&
            ReadData1_out == 0 &&
            ReadData2_out == 0 &&
            RegWrite_out == 0 &&
            MemRead_out == 0 &&
            MemWrite_out == 0 &&
            Branch_out == 0)
            $display("TEST 2 PASS: Pipeline flush");
        else
            $display("TEST 2 FAIL");
        // Test 4: Transfer after flush
        ID_EX_Flush = 0;
        PCPlus4_in = 32'd200;
        ReadData1_in = 32'd30;
        RegWrite_in = 1;
        #10;
        if (PCPlus4_out == 200 &&
            ReadData1_out == 30 &&
            RegWrite_out == 1)
            $display("TEST 3 PASS: Transfer after flush");
        else
            $display("TEST 3 FAIL");
        $display("ID/EX REGISTER TEST COMPLETED");

    end
endmodule
