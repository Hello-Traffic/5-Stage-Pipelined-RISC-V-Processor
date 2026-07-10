`timescale 1ns/1ps

module PipelineCPU_tb;

reg clk;
reg start;

PipelineCPU dut(
    .clk(clk),
    .start(start)
);

// Clock
always #5 clk = ~clk;

initial begin
    clk = 0;
    start = 0;

    $dumpfile("pipeline.vcd");
    $dumpvars(0, PipelineCPU_tb);

    #12;
    start = 1;

    #220;

    $display("\n========================================");
    $display("FINAL REGISTER VALUES");
    $display("========================================");
    $display("x0  = %h", dut.RegisterFile.regs[0]);
    $display("x1  = %h", dut.RegisterFile.regs[1]);
    $display("x2  = %h", dut.RegisterFile.regs[2]);
    $display("x3  = %h", dut.RegisterFile.regs[3]);
    $display("x4  = %h", dut.RegisterFile.regs[4]);
    $display("x5  = %h", dut.RegisterFile.regs[5]);
    $display("x6  = %h", dut.RegisterFile.regs[6]);
    $display("x7  = %h", dut.RegisterFile.regs[7]);
    $display("x8  = %h", dut.RegisterFile.regs[8]);
    $display("x9  = %h", dut.RegisterFile.regs[9]);
    $display("x10 = %h", dut.RegisterFile.regs[10]);
    $display("========================================");

    $finish;
end

always @(posedge clk) begin
    if(start) begin

        $display("\n==================================================");
        $display("Time           = %0t",$time);

        $display("PC             = %h", dut.PC);
        $display("Instruction     = %h", dut.IFID_Instruction);

        $display("\n----- ID Stage -----");
        $display("ReadReg1        = %0d", dut.ReadReg1);
        $display("ReadReg2        = %0d", dut.ReadReg2);
        $display("ReadData1       = %h", dut.ReadData1);
        $display("ReadData2       = %h", dut.ReadData2);
        $display("Immediate       = %h", dut.Immediate);

        $display("\n----- ID/EX -----");
        $display("IDEX_rs1        = %0d", dut.IDEX_rs1);
        $display("IDEX_rs2        = %0d", dut.IDEX_rs2);
        $display("IDEX_ReadData1  = %h", dut.IDEX_ReadData1);
        $display("IDEX_ReadData2  = %h", dut.IDEX_ReadData2);
        $display("IDEX_ALUCtl     = %b", dut.IDEX_ALUCtl);
        $display("IDEX_ALUSrc     = %b", dut.IDEX_ALUSrc);
        $display("IDEX_Branch     = %b", dut.IDEX_Branch);

        $display("\n----- Forwarding -----");
        $display("ForwardA        = %b", dut.ForwardA);
        $display("ForwardB        = %b", dut.ForwardB);
        $display("ForwardAData    = %h", dut.ForwardAData);
        $display("ForwardBData    = %h", dut.ForwardBData);

        $display("\n----- EX Stage -----");
        $display("ALUB            = %h", dut.ALUB);
        $display("ALUResult       = %h", dut.ALUResult);
        $display("Zero            = %b", dut.Zero);

        $display("\n----- Branch -----");
        $display("BranchTarget    = %h", dut.BranchTarget);
        $display("BranchTaken     = %b", dut.BranchTaken);

        $display("\n----- EX/MEM -----");
        $display("EXMEM_rd        = %0d", dut.EXMEM_rd);
        $display("EXMEM_ALUOut    = %h", dut.EXMEM_ALUOut);

        $display("\n----- MEM/WB -----");
        $display("MEMWB_rd        = %0d", dut.MEMWB_rd);
        $display("WriteBackData   = %h", dut.WriteBackData);

        $display("==================================================");

    end
end

endmodule