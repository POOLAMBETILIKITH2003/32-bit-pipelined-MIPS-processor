`timescale 1ns / 1ps

module control_unit (

    input wire [5:0] opcode,
    input wire [5:0] funct,

    output reg RegDst,
    output reg ALUSrc,
    output reg MemtoReg,
    output reg RegWrite,
    output reg MemRead,
    output reg MemWrite,
    output reg Branch,
    output reg [3:0] ALUControl

);

    always @(*) begin

        // Default values
        RegDst = 0;
        ALUSrc = 0;
        MemtoReg = 0;
        RegWrite = 0;
        MemRead = 0;
        MemWrite = 0;
        Branch = 0;
        ALUControl = 4'b0010;

        case (opcode)

            // R-type
            6'b000000: begin

                RegDst = 1;
                RegWrite = 1;

                case (funct)

                    6'h20: ALUControl = 4'b0010; // ADD
                    6'h22: ALUControl = 4'b0110; // SUB
                    6'h24: ALUControl = 4'b0000; // AND
                    6'h25: ALUControl = 4'b0001; // OR

                    default: begin
                        RegWrite = 0;
                    end

                endcase

            end

            // LW
            6'h23: begin
                ALUSrc = 1;
                MemtoReg = 1;
                RegWrite = 1;
                MemRead = 1;
                ALUControl = 4'b0010;
            end

            // SW
            6'h2B: begin
                ALUSrc = 1;
                MemWrite = 1;
                ALUControl = 4'b0010;
            end

            // ADDI
            6'h08: begin
                ALUSrc = 1;
                RegWrite = 1;
                ALUControl = 4'b0010;
            end

            // BEQ
            6'h04: begin
                Branch = 1;
                ALUControl = 4'b0110;
            end

            default: begin
                // Unsupported instruction: no operation
            end

        endcase

    end

endmodule
