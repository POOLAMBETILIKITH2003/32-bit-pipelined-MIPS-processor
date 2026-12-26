`timescale 1ns / 1ps
module register_file (
    input wire clk,
    input wire RegWrite,
    input wire [4:0] ReadReg1,
    input wire [4:0] ReadReg2,
    input wire [4:0] WriteReg,
    input wire [31:0] WriteData,
    output wire [31:0] ReadData1,
    output wire [31:0] ReadData2
);
    reg [31:0] registers [0:31];
    // Initialize registers for simulation
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            registers[i] = 32'b0;
    end
    // Synchronous write
    always @(posedge clk) begin
        if (RegWrite && WriteReg != 5'd0)
            registers[WriteReg] <= WriteData;
        registers[0] <= 32'b0;
    end
    // Asynchronous reads
    assign ReadData1 = registers[ReadReg1];
    assign ReadData2 = registers[ReadReg2];
endmodule