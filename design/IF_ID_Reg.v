module IF_ID_Reg(
    input clk,
    input rst,
    input enable,
    input flush,

    input  [31:0] pc_in,
    input  [31:0] pc4_in,
    input  [31:0] instr_in,

    output reg [31:0] pc_out,
    output reg [31:0] pc4_out,
    output reg [31:0] instr_out
);

always @(posedge clk) begin
    if (rst || flush) begin
        pc_out    <= 32'd0;
        pc4_out   <= 32'd0;
        instr_out <= 32'd0;
    end
    else if (enable) begin
        pc_out    <= pc_in;
        pc4_out   <= pc4_in;
        instr_out <= instr_in;
    end
    // else: hold previous values (stall)
end

endmodule
