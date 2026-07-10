module InstructionMemory(
    input  [31:0] readAddr,
    output reg [31:0] inst
);

reg [31:0] insts [0:31];

initial begin
    $readmemh("TEST_INSTRUCTIONS.mem", insts);
end

always @(*) begin
    if (readAddr[31:2] < 32)
        inst = insts[readAddr[31:2]];
    else
        inst = 32'h00000013;    // NOP
end

endmodule