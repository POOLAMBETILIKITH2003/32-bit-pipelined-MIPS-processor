`timescale 1ns / 1ps
module alu (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  ALU_Control,
    output reg  [31:0] Result,
    output wire        Zero
);
    always @(*) begin
        case (ALU_Control)
            4'b0000: Result = A & B;
            4'b0001: Result = A | B;
            4'b0010: Result = A + B;
            4'b0110: Result = A - B;
            4'b0111: Result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
            4'b1100: Result = ~(A | B);
            default: Result = 32'b0;
        endcase
    end
    assign Zero = (Result == 32'b0);
endmodule
