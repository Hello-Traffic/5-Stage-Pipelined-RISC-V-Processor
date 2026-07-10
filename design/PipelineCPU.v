module PipelineCPU(
    input clk,
    input start
);

// IF Stage
wire [31:0] PC;
wire [31:0] NextPC;
wire [31:0] PCPlus4;
wire [31:0] Instruction;
// IF/ID Register
wire [31:0] IFID_PC;
wire [31:0] IFID_PCPlus4;
wire [31:0] IFID_Instruction;
// Hazard Unit
wire PCWrite;
wire IFID_Write;
wire IFID_Flush;
wire BranchTaken;

PC m_PC(
    .clk(clk),
    .rst(~start),
    .enable(PCWrite),
    .pc_i(NextPC),
    .pc_o(PC)
);

Adder m_Adder_PC4(
    .a(PC),
    .b(32'd4),
    .sum(PCPlus4)
);

InstructionMemory m_InstMem(
    .readAddr(PC),
    .inst(Instruction)
);

assign IFID_Flush = BranchTaken;

IF_ID_Reg IF_ID(
    .clk(clk),
    .rst(~start),
    .enable(IFID_Write),
    .flush(IFID_Flush),
    .pc_in(PC),
    .pc4_in(PCPlus4),
    .instr_in(Instruction),
    .pc_out(IFID_PC),
    .pc4_out(IFID_PCPlus4),
    .instr_out(IFID_Instruction)
);

// ID Stage
// Register File
wire [31:0] ReadData1;
wire [31:0] ReadData2;
wire [31:0] Immediate;
// Register Numbers
wire [4:0] ReadReg1;
wire [4:0] ReadReg2;
wire [4:0] WriteReg;
// Control
wire Branch;
wire MemRead;
wire MemWrite;
wire ALUSrc;
wire RegWrite;
wire MemtoReg;
wire [1:0] ALUOp;
wire [3:0] ALUCtl;
wire IDEX_MemRead;
wire IDEX_MemtoReg;
wire [4:0] IDEX_rd;
wire IDEX_Flush;
wire [4:0] MEMWB_rd;
wire MEMWB_RegWrite;
wire [31:0] WriteBackData;

assign ReadReg1 = IFID_Instruction[19:15];
assign ReadReg2 = IFID_Instruction[24:20];
assign WriteReg = IFID_Instruction[11:7];

Control m_Control(
    .opcode(IFID_Instruction[6:0]),
    .branch(Branch),
    .memRead(MemRead),
    .memtoReg(MemtoReg),
    .ALUOp(ALUOp),
    .memWrite(MemWrite),
    .ALUSrc(ALUSrc),
    .regWrite(RegWrite)
);

Register RegisterFile(
    .clk(clk),
    .rst(~start),
    .regWrite(MEMWB_RegWrite),
    .writeReg(MEMWB_rd),
    .writeData(WriteBackData),
    .readReg1(ReadReg1),
    .readReg2(ReadReg2),
    .readData1(ReadData1),
    .readData2(ReadData2)
);

ImmGen #(.Width(32)) m_ImmGen(
    .inst(IFID_Instruction),
    .imm(Immediate)
);

ALUCtrl m_ALUCtrl(
    .ALUOp(ALUOp),
    .funct7(IFID_Instruction[30]),
    .funct3(IFID_Instruction[14:12]),
    .ALUCtl(ALUCtl)
);

HazardDetectionUnit HazardUnit(
    .ID_EX_MemRead(IDEX_MemRead),
    .ID_EX_rd(IDEX_rd),
    .IF_ID_rs1(IFID_Instruction[19:15]),
    .IF_ID_rs2(IFID_Instruction[24:20]),
    .PCWrite(PCWrite),
    .IF_ID_Write(IFID_Write),
    .ID_EX_Flush(IDEX_Flush)
);

// ID/EX outputs
wire [31:0] IDEX_PC;
wire [31:0] IDEX_PC4;
wire [31:0] IDEX_ReadData1;
wire [31:0] IDEX_ReadData2;
wire [31:0] IDEX_Imm;
wire [4:0] IDEX_rs1;
wire [4:0] IDEX_rs2;
wire IDEX_RegWrite;
wire IDEX_MemWrite;
wire IDEX_ALUSrc;
wire EXMEM_MemtoReg;
wire MEMWB_MemtoReg;
wire IDEX_Branch;
wire [3:0] IDEX_ALUCtl;

ID_EX_Reg ID_EX(
    .clk(clk),
    .rst(~start),
    .enable(1'b1),
    .flush(BranchTaken),
    // Data
    .pc_in(IFID_PC),
    .pc4_in(IFID_PCPlus4),
    .rs1_data_in(ReadData1),
    .rs2_data_in(ReadData2),
    .imm_in(Immediate),
    .rs1_in(ReadReg1),
    .rs2_in(ReadReg2),
    .rd_in(WriteReg),
    // Control
    .regWrite_in(RegWrite),
    .memRead_in(MemRead),
    .memWrite_in(MemWrite),
    .aluSrc_in(ALUSrc),
    .aluControl_in(ALUCtl),
    .memtoReg_in(MemtoReg),
    .branch_in(Branch),
    // Outputs
    .pc_out(IDEX_PC),
    .pc4_out(IDEX_PC4),
    .rs1_data_out(IDEX_ReadData1),
    .rs2_data_out(IDEX_ReadData2),
    .imm_out(IDEX_Imm),
    .rs1_out(IDEX_rs1),
    .rs2_out(IDEX_rs2),
    .rd_out(IDEX_rd),
    .regWrite_out(IDEX_RegWrite),
    .memRead_out(IDEX_MemRead),
    .memWrite_out(IDEX_MemWrite),
    .aluSrc_out(IDEX_ALUSrc),
    .aluControl_out(IDEX_ALUCtl),
    .memtoReg_out(IDEX_MemtoReg),
    .branch_out(IDEX_Branch)

);

//==================================================
// EX Stage
//==================================================
// Forwarding
wire [1:0] ForwardA;
wire [1:0] ForwardB;
// Forwarded operands
wire [31:0] ForwardAData;
wire [31:0] ForwardBData;
// Final ALU B input
wire [31:0] ALUB;
// Branch
wire [31:0] BranchTarget;
wire Zero;
// EX/MEM outputs
wire [31:0] EXMEM_ALUOut;
wire [31:0] EXMEM_WriteData;
wire [31:0] EXMEM_PC4;
wire [4:0] EXMEM_rd;
wire EXMEM_RegWrite;
wire EXMEM_MemRead;
wire EXMEM_MemWrite;


ForwardingUnit ForwardUnit(
    .ID_EX_rs1(IDEX_rs1),
    .ID_EX_rs2(IDEX_rs2),
    .EX_MEM_rd(EXMEM_rd),
    .MEM_WB_rd(MEMWB_rd),
    .EX_MEM_RegWrite(EXMEM_RegWrite),
    .MEM_WB_RegWrite(MEMWB_RegWrite),
    .ForwardA(ForwardA),
    .ForwardB(ForwardB)
);


Mux3to1 ForwardMuxA(
    .sel(ForwardA),
    .s0(IDEX_ReadData1),
    .s1(WriteBackData),
    .s2(EXMEM_ALUOut),
    .out(ForwardAData)
);

Mux3to1 ForwardMuxB(
    .sel(ForwardB),
    .s0(IDEX_ReadData2),
    .s1(WriteBackData),
    .s2(EXMEM_ALUOut),
    .out(ForwardBData)
);

Mux2to1 #(.size(32)) ALUSrcMux(
    .sel(IDEX_ALUSrc),
    .s0(ForwardBData),
    .s1(IDEX_Imm),
    .out(ALUB)
);

wire [31:0] ALUResult;
ALU ALU(
    .ALUCtl(IDEX_ALUCtl),
    .A(ForwardAData),
    .B(ALUB),
    .ALUOut(ALUResult),
    .zero(Zero)

);

wire [31:0] ShiftedImm;
ShiftLeftOne Shift(
    .i(IDEX_Imm),
    .o(ShiftedImm)
);

Adder BranchAdder(
    .a(IDEX_PC),
    .b(IDEX_Imm),
    .sum(BranchTarget)
);


assign BranchTaken = IDEX_Branch & Zero;

Mux2to1 #(.size(32)) PCMux(
    .sel(BranchTaken),
    .s0(PCPlus4),
    .s1(BranchTarget),
    .out(NextPC)
);

wire [31:0] StoreData;
assign StoreData = ForwardBData;

EX_MEM_Reg EX_MEM(
    .clk(clk),
    .rst(~start),
    .enable(1'b1),
    .flush(1'b0),
    .alu_result_in(ALUResult),
    .write_data_in(StoreData),
    .pc4_in(IDEX_PC4),
    .rd_in(IDEX_rd),
    .memRead_in(IDEX_MemRead),
    .memWrite_in(IDEX_MemWrite),
    .regWrite_in(IDEX_RegWrite),
    .memtoReg_in(IDEX_MemtoReg),
    .alu_result_out(EXMEM_ALUOut),
    .write_data_out(EXMEM_WriteData),
    .pc4_out(EXMEM_PC4),
    .rd_out(EXMEM_rd),
    .memRead_out(EXMEM_MemRead),
    .memWrite_out(EXMEM_MemWrite),
    .regWrite_out(EXMEM_RegWrite),
    .memtoReg_out(EXMEM_MemtoReg)
);

// MEM Stage

// Data Memory Output
wire [31:0] MemReadData;
// MEM/WB Outputs
wire [31:0] MEMWB_ReadData;
wire [31:0] MEMWB_ALUOut;
wire [31:0] MEMWB_PC4;



DataMemory DataMem(
    .clk(clk),
    .rst(start),
    .memWrite(EXMEM_MemWrite),
    .memRead(EXMEM_MemRead),
    .address(EXMEM_ALUOut),
    .writeData(EXMEM_WriteData),
    .readData(MemReadData)
);

MEM_WB_Reg MEM_WB(
    .clk(clk),
    .rst(~start),
    .enable(1'b1),
    .flush(1'b0),
    .read_data_in(MemReadData),
    .alu_result_in(EXMEM_ALUOut),
    .pc4_in(EXMEM_PC4),
    .rd_in(EXMEM_rd),
    .regWrite_in(EXMEM_RegWrite),
    .memtoReg_in(EXMEM_MemtoReg),
    .read_data_out(MEMWB_ReadData),
    .alu_result_out(MEMWB_ALUOut),
    .pc4_out(MEMWB_PC4),
    .rd_out(MEMWB_rd),
    .regWrite_out(MEMWB_RegWrite),
    .memtoReg_out(MEMWB_MemtoReg)
);

// WB Stage

Mux2to1 #(.size(32)) WriteBackMux(
    .sel(MEMWB_MemtoReg),
    .s0(MEMWB_ALUOut),
    .s1(MEMWB_ReadData),
    .out(WriteBackData)
);

endmodule