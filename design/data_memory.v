`timescale 1ns / 1ps

module data_memory (

    input wire clk,
    input wire MemRead,
    input wire MemWrite,

    input wire [31:0] Address,
    input wire [31:0] WriteData,

    output wire [31:0] ReadData

);

    reg [31:0] memory [0:255];

    integer i;

    // Initialize data memory
    initial begin

        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'b0;

    end

    // Synchronous write
    always @(posedge clk) begin

        if (MemWrite)
            memory[Address[9:2]] <= WriteData;

    end

    // Asynchronous read
    assign ReadData = MemRead ?
                      memory[Address[9:2]] : 32'b0;

endmodule
