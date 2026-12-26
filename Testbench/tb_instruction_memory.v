`timescale 1ns / 1ps
module tb_instruction_memory;
    reg [31:0] PC;
    wire [31:0] Instruction;
    instruction_memory uut (
        .PC(PC),
        .Instruction(Instruction)
    );
    initial begin
        PC = 32'd0;
        #10;
        $display("Instruction 0 = %h", Instruction);
        PC = 32'd4;
        #10;
        $display("Instruction 1 = %h", Instruction);
        PC = 32'd8;
        #10;
        $display("Instruction 2 = %h", Instruction);
        PC = 32'd12;
        #10;
        $display("Instruction 3 = %h", Instruction);
        PC = 32'd16;
        #10;
        $display("Instruction 4 = %h", Instruction);
        $finish;
    end
endmodule