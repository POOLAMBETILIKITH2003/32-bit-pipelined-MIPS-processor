`timescale 1ns / 1ps
module tb_alu;
    reg [31:0] A;
    reg [31:0] B;
    reg [3:0] ALU_Control;
    wire [31:0] Result;
    wire Zero;
    alu uut (
        .A(A),
        .B(B),
        .ALU_Control(ALU_Control),
        .Result(Result),
        .Zero(Zero)
    );
    initial begin
        A = 32'd10;
        B = 32'd5;
        ALU_Control = 4'b0010;
        #10;
        $display("ADD Result = %d", Result);
        ALU_Control = 4'b0110;
        #10;
        $display("SUB Result = %d", Result);
        ALU_Control = 4'b0000;
        #10;
        $display("AND Result = %d", Result);
        ALU_Control = 4'b0001;
        #10;
        $display("OR Result = %d", Result);
        ALU_Control = 4'b0111;
        #10;
        $display("SLT Result = %d", Result);
        ALU_Control = 4'b1100;
        #10;
        $display("NOR Result = %h", Result);
        A = 32'd10;
        B = 32'd10;
        ALU_Control = 4'b0110;
        #10;
        $display("Zero Flag = %b", Zero);
        $finish;
    end
endmodule