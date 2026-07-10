# 5-Stage Pipelined RISC-V Processor

A 32-bit RISC-V processor implemented in Verilog using a classic five-stage pipeline. The design includes data forwarding, load-use hazard detection, pipeline stalling, and control-hazard handling for branch instructions.

## Pipeline Architecture

The processor is divided into five stages:

1. **Instruction Fetch (IF)**  
   Fetches the instruction from instruction memory and calculates `PC + 4`.

2. **Instruction Decode (ID)**  
   Decodes the instruction, reads the source registers, generates the immediate value, and produces the required control signals.

3. **Execute (EX)**  
   Performs arithmetic and logical operations, resolves branch conditions, and calculates branch target addresses.

4. **Memory Access (MEM)**  
   Performs load and store operations using the data memory.

5. **Write Back (WB)**  
   Writes the ALU result or loaded memory data back to the register file.

Pipeline registers are placed between each stage:

- IF/ID
- ID/EX
- EX/MEM
- MEM/WB

## Features

- 32-bit RISC-V processor
- Five-stage pipelined architecture
- Modular Verilog design
- Arithmetic and logical instruction support
- Load and store operations
- Conditional branch support
- EX/MEM data forwarding
- MEM/WB data forwarding
- Load-use hazard detection
- One-cycle pipeline stall for load-use dependencies
- Bubble insertion during pipeline stalls
- Pipeline flushing for taken branches
- Byte-addressable data memory
- Waveform generation for GTKWave

## Hazard Handling

### Data Forwarding

The forwarding unit resolves most read-after-write dependencies without stalling the pipeline.

Data can be forwarded from:

- EX/MEM pipeline stage
- MEM/WB pipeline stage

### Load-Use Hazard

When an instruction immediately depends on data being loaded from memory, the hazard detection unit:

- Stalls the program counter
- Stalls the IF/ID pipeline register
- Inserts a bubble into the ID/EX pipeline register

### Control Hazards

Branch instructions are resolved in the execute stage.

When a branch is taken:

- The program counter is redirected to the branch target
- Wrong-path instructions are flushed
- A bubble is inserted into the pipeline

## Supported Instructions

The current implementation supports a subset of the RV32I instruction set.

## Supported Instructions

The processor currently supports the following RV32I instructions:

- **Arithmetic:** `ADD`, `SUB`, `ADDI`
- **Logical:** `AND`, `OR`, `XOR`, `ANDI`, `ORI`, `XORI`
- **Shift:** `SLL`, `SRL`, `SRA`
- **Comparison:** `SLT`, `SLTI`
- **Memory:** `LW`, `SW`
- **Branch:** `BEQ`, `BNE`, `BGE`

## Project Structure

```text
5-Stage-Pipelined-RISC-V-Processor/
│
├── design/
│   ├── PipelineCPU.v
│   ├── ForwardingUnit.v
│   ├── HazardDetectionUnit.v
│   ├── IF_ID_Reg.v
│   ├── ID_EX_Reg.v
│   ├── EX_MEM_Reg.v
│   ├── MEM_WB_Reg.v
│   └── Other processor modules
│
├── Testbench/
│   └── PipelineCPU_tb.v
│
├── TestPrograms/
│   └── TEST_INSTRUCTIONS.mem
│
└── README.md
