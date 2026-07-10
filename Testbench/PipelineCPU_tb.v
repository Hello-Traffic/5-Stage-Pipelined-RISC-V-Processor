`timescale 1ns/1ps

module PipelineCPU_tb;

    reg clk;
    reg start;

    // Instantiate the pipelined processor
    PipelineCPU dut (
        .clk(clk),
        .start(start)
    );

    // Generate clock
    // Time period = 10 ns
    always #5 clk = ~clk;

    initial begin

        // Initial values
        clk   = 1'b0;
        start = 1'b0;

        // Generate waveform file for GTKWave
        $dumpfile("pipeline.vcd");
        $dumpvars(0, PipelineCPU_tb);

        // Keep processor in reset
        #12;

        // Start processor execution
        start = 1'b1;

        // Allow enough time for all instructions
        // to complete the five pipeline stages
        #220;

        // Display final register values
        $display("");
        $display("========================================");
        $display("       FINAL REGISTER VALUES");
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

endmodule
