`timescale 1ns / 1ps
module tb_register_file;
    reg clk;
    reg RegWrite;
    reg [4:0] ReadReg1;
    reg [4:0] ReadReg2;
    reg [4:0] WriteReg;
    reg [31:0] WriteData;
    wire [31:0] ReadData1;
    wire [31:0] ReadData2;
    register_file uut (
        .clk(clk),
        .RegWrite(RegWrite),
        .ReadReg1(ReadReg1),
        .ReadReg2(ReadReg2),
        .WriteReg(WriteReg),
        .WriteData(WriteData),
        .ReadData1(ReadData1),
        .ReadData2(ReadData2)
    );
    // Clock generation
    always #5 clk = ~clk;
    initial begin
        clk = 0;
        RegWrite = 0;
        ReadReg1 = 0;
        ReadReg2 = 0;
        WriteReg = 0;
        WriteData = 0;
        // Write 100 into register 1
        #10;
        RegWrite = 1;
        WriteReg = 1;
        WriteData = 100;
        #10;
        // Write 200 into register 2
        WriteReg = 2;
        WriteData = 200;
        #10;
        // Read registers 1 and 2
        RegWrite = 0;
        ReadReg1 = 1;
        ReadReg2 = 2;
        #10;
        $display("Register 1 = %d", ReadData1);
        $display("Register 2 = %d", ReadData2);
        // Verify register zero
        ReadReg1 = 0;
        #5;
        $display("Register 0 = %d", ReadData1);
        // Attempt writing to register zero
        RegWrite = 1;
        WriteReg = 0;
        WriteData = 999;
        #10;
        ReadReg1 = 0;
        #5;
        $display("Register 0 after attempted write = %d", ReadData1);
        $finish;
    end
endmodule