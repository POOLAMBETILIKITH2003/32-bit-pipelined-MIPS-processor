`timescale 1ns / 1ps

module tb_data_memory;

reg clk;
    reg MemRead;
    reg MemWrite;

reg [31:0] Address;
    reg [31:0] WriteData;

    wire [31:0] ReadData;

data_memory uut (
        .clk(clk),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .Address(Address),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

    always #5 clk = ~clk;

    initial begin

clk = 0;
        MemRead = 0;
        MemWrite = 0;
        Address = 0;
        WriteData = 0;

// Store 100 at address 0
        #10;
        Address = 32'd0;
        WriteData = 32'd100;
        MemWrite = 1;

#10;
        MemWrite = 0;

// Store 200 at address 4
        Address = 32'd4;
        WriteData = 32'd200;
        MemWrite = 1;

#10;
        MemWrite = 0;

// Read address 0
        Address = 32'd0;
        MemRead = 1;

#5;
        $display("Memory[0] = %d", ReadData);

// Read address 4
        Address = 32'd4;

#5;
        $display("Memory[1] = %d", ReadData);

// Disable read
        MemRead = 0;

#5;
        $display("Read disabled = %d", ReadData);

        $finish;

    end

endmodule