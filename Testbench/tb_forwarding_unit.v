`timescale 1ns / 1ps

module tb_forwarding_unit;

    reg [4:0] ID_EX_Rs, ID_EX_Rt;
    reg EX_MEM_RegWrite, MEM_WB_RegWrite;
    reg [4:0] EX_MEM_Rd, MEM_WB_Rd;

    wire [1:0] ForwardA, ForwardB;

    forwarding_unit uut (
        .ID_EX_Rs(ID_EX_Rs),
        .ID_EX_Rt(ID_EX_Rt),
        .EX_MEM_RegWrite(EX_MEM_RegWrite),
        .EX_MEM_Rd(EX_MEM_Rd),
        .MEM_WB_RegWrite(MEM_WB_RegWrite),
        .MEM_WB_Rd(MEM_WB_Rd),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
    );

    initial begin
        ID_EX_Rs = 1;
        ID_EX_Rt = 2;
        EX_MEM_RegWrite = 0;
        EX_MEM_Rd = 0;
        MEM_WB_RegWrite = 0;
        MEM_WB_Rd = 0;

        #10;
        if (ForwardA == 0 && ForwardB == 0)
            $display("TEST 1 PASS: No forwarding");

        // EX/MEM forwarding
        EX_MEM_RegWrite = 1;
        EX_MEM_Rd = 1;
        #10;
        if (ForwardA == 2'b10)
            $display("TEST 2 PASS: EX/MEM forwarding");

        // MEM/WB forwarding
        EX_MEM_RegWrite = 0;
        MEM_WB_RegWrite = 1;
        MEM_WB_Rd = 2;
        #10;
        if (ForwardB == 2'b01)
            $display("TEST 3 PASS: MEM/WB forwarding");

        // EX/MEM priority
        EX_MEM_RegWrite = 1;
        EX_MEM_Rd = 2;
        #10;
        if (ForwardB == 2'b10)
            $display("TEST 4 PASS: EX/MEM priority");

        // Register zero must not be forwarded
        ID_EX_Rs = 0;
        EX_MEM_Rd = 0;
        MEM_WB_Rd = 0;
        #10;
        if (ForwardA == 0)
            $display("TEST 5 PASS: Register zero protection");

        $display("FORWARDING UNIT TEST COMPLETED");
        $finish;
    end

endmodule