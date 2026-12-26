`timescale 1ns / 1ps

module forwarding_unit (
    input wire [4:0] ID_EX_Rs,
    input wire [4:0] ID_EX_Rt,

    input wire EX_MEM_RegWrite,
    input wire [4:0] EX_MEM_Rd,

    input wire MEM_WB_RegWrite,
    input wire [4:0] MEM_WB_Rd,

    output reg [1:0] ForwardA,
    output reg [1:0] ForwardB
);

    always @(*) begin
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // Forward from EX/MEM stage
        if (EX_MEM_RegWrite &&
            (EX_MEM_Rd != 0) &&
            (EX_MEM_Rd == ID_EX_Rs))
            ForwardA = 2'b10;

        if (EX_MEM_RegWrite &&
            (EX_MEM_Rd != 0) &&
            (EX_MEM_Rd == ID_EX_Rt))
            ForwardB = 2'b10;

        // Forward from MEM/WB stage
        // EX/MEM has priority when both match
        if (MEM_WB_RegWrite &&
            (MEM_WB_Rd != 0) &&
            (MEM_WB_Rd == ID_EX_Rs) &&
            !(EX_MEM_RegWrite &&
              (EX_MEM_Rd != 0) &&
              (EX_MEM_Rd == ID_EX_Rs)))
            ForwardA = 2'b01;

        if (MEM_WB_RegWrite &&
            (MEM_WB_Rd != 0) &&
            (MEM_WB_Rd == ID_EX_Rt) &&
            !(EX_MEM_RegWrite &&
              (EX_MEM_Rd != 0) &&
              (EX_MEM_Rd == ID_EX_Rt)))
            ForwardB = 2'b01;
    end
endmodule