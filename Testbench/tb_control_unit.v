`timescale 1ns / 1ps

module tb_control_unit;

    reg [5:0] opcode;
    reg [5:0] funct;

    wire RegDst;
    wire ALUSrc;
    wire MemtoReg;
    wire RegWrite;
    wire MemRead;
    wire MemWrite;
    wire Branch;
    wire [3:0] ALUControl;

    control_unit uut (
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

    task check_control;
        input [8*10-1:0] instruction_name;
        begin
            #10;
            $display(
                "%0s | RegDst=%b ALUSrc=%b MemtoReg=%b RegWrite=%b MemRead=%b MemWrite=%b Branch=%b ALUControl=%b",
                instruction_name,
                RegDst, ALUSrc, MemtoReg, RegWrite,
                MemRead, MemWrite, Branch, ALUControl
            );
        end
    endtask

    initial begin

        // ADD
        opcode = 6'b000000;
        funct = 6'h20;
        check_control("ADD");

        // SUB
        opcode = 6'b000000;
        funct = 6'h22;
        check_control("SUB");

        // AND
        opcode = 6'b000000;
        funct = 6'h24;
        check_control("AND");

        // OR
        opcode = 6'b000000;
        funct = 6'h25;
        check_control("OR");

        // LW
        opcode = 6'h23;
        funct = 0;
        check_control("LW");

        // SW
        opcode = 6'h2B;
        funct = 0;
        check_control("SW");

        // ADDI
        opcode = 6'h08;
        funct = 0;
        check_control("ADDI");

        // BEQ
        opcode = 6'h04;
        funct = 0;
        check_control("BEQ");

        // Unsupported opcode
        opcode = 6'h3F;
        funct = 0;
        check_control("INVALID");

        $finish;

    end

endmodule
