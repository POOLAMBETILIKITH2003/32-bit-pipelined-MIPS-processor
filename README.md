# 32-bit-pipelined-MIPS-processor

Design and simulation of a 32-bit, 5-stage pipelined MIPS processor using Verilog and Xilinx Vivado 2016.2.

# 32-bit 5-Stage Pipelined MIPS Processor

A Verilog implementation of a classic 32-bit, 5-stage pipelined MIPS processor, developed and simulated using **Xilinx Vivado 2016.2**.

## Project Overview

This project implements a simplified MIPS processor using a five-stage pipeline architecture. It demonstrates instruction execution, pipeline registers, data forwarding, hazard detection, memory access and writeback.

## Architecture

The processor consists of five stages:

1. **IF – Instruction Fetch:** Fetches instructions from instruction memory.
2. **ID – Instruction Decode:** Decodes instructions and reads register operands.
3. **EX – Execute:** Performs arithmetic, logical and branch comparison operations.
4. **MEM – Memory Access:** Performs data memory read and write operations.
5. **WB – Write Back:** Writes results into the register file.

## Features

- 32-bit datapath
- 32 general-purpose registers
- Five-stage pipelined architecture
- Arithmetic and logical operations
- Instruction and data memory
- Data forwarding unit
- Load-use hazard detection
- Branch handling and pipeline flushing
- Verilog testbenches for individual modules and integrated design

## Supported Instructions

| Instruction | Operation |
|---|---|
| ADD | Register addition |
| SUB | Register subtraction |
| AND | Bitwise AND |
| OR | Bitwise OR |
| ADDI | Immediate addition |
| LW | Load word |
| SW | Store word |
| BEQ | Branch if equal |

## Tools Used

- Verilog HDL
- Xilinx Vivado 2016.2
- GitHub

## Repository Structure

```text
32-bit-pipelined-MIPS-processor/
├── Design/
├── Testbench/
├── Simulation_Results/
└── README.md
```

## Verification

Individual module testbenches and an integrated processor testbench were used for functional verification.

The integrated test program checks arithmetic operations, memory operations, forwarding, load-use handling and branch execution.

**Simulation:** Initial integrated testbench passed all six reported checks.

**Synthesis:** Completed without errors in Vivado 2016.2.

## Simulation Evidence

See the `Simulation_Results/` directory for actual Vivado waveform screenshots, Tcl Console results and synthesis evidence.

## Future Improvements

- Expand the supported MIPS instruction set.
- Add further hazard and forwarding test cases.
- Explore FPGA implementation and hardware validation.
- Investigate power and performance optimization.

## Author

**Poolambeti Likith**
