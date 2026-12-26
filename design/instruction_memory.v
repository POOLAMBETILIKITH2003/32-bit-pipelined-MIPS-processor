`timescale 1ns / 1ps
module instruction_memory (
    input wire [31:0] PC,
    output wire [31:0] Instruction
);
    reg [31:0] memory [0:255];
    integer i;
    // Initialize instruction memory
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'b0;
        // Test program
        memory[0] = 32'h00221820; // ADD
        memory[1] = 32'h00432022; // SUB
        memory[2] = 32'h00642824; // AND
        memory[3] = 32'h00853025; // OR
        memory[4] = 32'h00A63826; // XOR
    end
    // Word-aligned instruction access
    assign Instruction = memory[PC[9:2]];
endmodule