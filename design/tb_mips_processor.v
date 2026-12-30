`timescale 1ns / 1ps

module tb_mips_processor;

reg clk;
    reg reset;

wire debug_WB_RegWrite;
    wire [4:0] debug_WB_WriteReg;
    wire [31:0] debug_WB_WriteData;

wire debug_MemWrite;
    wire [31:0] debug_MemAddress;
    wire [31:0] debug_MemWriteData;

    reg [31:0] observed_regs [0:31];

reg memory_write_seen;
    reg [31:0] observed_mem_address;
    reg [31:0] observed_mem_data;

integer i;
    integer errors;

mips_processor DUT (
        .clk(clk),
        .reset(reset),

.debug_WB_RegWrite(debug_WB_RegWrite),
        .debug_WB_WriteReg(debug_WB_WriteReg),
        .debug_WB_WriteData(debug_WB_WriteData),

.debug_MemWrite(debug_MemWrite),
        .debug_MemAddress(debug_MemAddress),
        .debug_MemWriteData(debug_MemWriteData)
    );

    always #5 clk = ~clk;

// Monitor register writes and memory writes
    always @(posedge clk) begin
        if (reset) begin
            memory_write_seen = 0;
        end
        else begin

if (debug_WB_RegWrite &&
                debug_WB_WriteReg != 0) begin

observed_regs[debug_WB_WriteReg] =
                    debug_WB_WriteData;
            end

if (debug_MemWrite) begin
                memory_write_seen = 1;
                observed_mem_address = debug_MemAddress;
                observed_mem_data = debug_MemWriteData;
            end

end
    end

    initial begin

clk = 0;
        reset = 1;
        errors = 0;

memory_write_seen = 0;
        observed_mem_address = 0;
        observed_mem_data = 0;

        for (i = 0; i <32; i = i + 1)
            observed_regs[i] = 0;

// Reset
        #20;
        reset = 0;

// Execute processor program
        repeat (50)
            @(posedge clk);

        #2;

$display("");
        $display("================================");
        $display(" MIPS PROCESSOR TEST RESULTS");
        $display("================================");

// TEST 1: ADD
        if (observed_regs[3] == 32'd30)
            $display("TEST 1 PASS: ADD R3 = 30");
        else begin
            $display("TEST 1 FAIL: R3 = %0d",
                     observed_regs[3]);
            errors = errors + 1;
        end

// TEST 2: SUB
        if (observed_regs[4] == 32'd20)
            $display("TEST 2 PASS: SUB R4 = 20");
        else begin
            $display("TEST 2 FAIL: R4 = %0d",
                     observed_regs[4]);
            errors = errors + 1;
        end

// TEST 3: LW
        if (observed_regs[5] == 32'd20)
            $display("TEST 3 PASS: LW R5 = 20");
        else begin
            $display("TEST 3 FAIL: R5 = %0d",
                     observed_regs[5]);
            errors = errors + 1;
        end

// TEST 4: Load-use hazard
        if (observed_regs[6] == 32'd40)
            $display("TEST 4 PASS: Load-use R6 = 40");
        else begin
            $display("TEST 4 FAIL: R6 = %0d",
                     observed_regs[6]);
            errors = errors + 1;
        end

// TEST 5: Branch
        if (observed_regs[9] == 32'd42)
            $display("TEST 5 PASS: BEQ branch successful");
        else begin
            $display("TEST 5 FAIL: R9 = %0d",
                     observed_regs[9]);
            errors = errors + 1;
        end

// TEST 6: SW
        if (memory_write_seen &&
            observed_mem_address == 0 &&
            observed_mem_data == 20)
            $display("TEST 6 PASS: SW Memory[0] = 20");
        else begin
            $display("TEST 6 FAIL: Store operation");
            errors = errors + 1;
        end

        $display("--------------------------------");

if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TOTAL FAILURES = %0d", errors);

        $display("================================");

        $finish;

    end

endmodule