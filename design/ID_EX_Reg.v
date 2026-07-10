module ID_EX_Reg(
    input clk,
    input rst,
    input enable,
    input flush,

    //========================
    // Data Signals
    //========================
    input  [31:0] pc_in,
    input  [31:0] pc4_in,
    input  [31:0] rs1_data_in,
    input  [31:0] rs2_data_in,
    input  [31:0] imm_in,

    input  [4:0] rs1_in,
    input  [4:0] rs2_in,
    input  [4:0] rd_in,

    //========================
    // Control Signals
    //========================
    input        regWrite_in,
    input        memRead_in,
    input        memWrite_in,
    input        aluSrc_in,
    input  [3:0] aluControl_in,
    input        memtoReg_in,
    input        branch_in,

    //========================
    // Outputs
    //========================
    output reg [31:0] pc_out,
    output reg [31:0] pc4_out,
    output reg [31:0] rs1_data_out,
    output reg [31:0] rs2_data_out,
    output reg [31:0] imm_out,

    output reg [4:0] rs1_out,
    output reg [4:0] rs2_out,
    output reg [4:0] rd_out,

    output reg       regWrite_out,
    output reg       memRead_out,
    output reg       memWrite_out,
    output reg       aluSrc_out,
    output reg [3:0] aluControl_out,
    output reg       memtoReg_out,
    output reg       branch_out
);

always @(posedge clk) begin

    if (rst) begin

        // Data
        pc_out         <= 32'b0;
        pc4_out        <= 32'b0;
        rs1_data_out   <= 32'b0;
        rs2_data_out   <= 32'b0;
        imm_out        <= 32'b0;

        rs1_out        <= 5'b0;
        rs2_out        <= 5'b0;
        rd_out         <= 5'b0;

        // Control
        regWrite_out   <= 1'b0;
        memRead_out    <= 1'b0;
        memWrite_out   <= 1'b0;
        aluSrc_out     <= 1'b0;
        aluControl_out <= 4'b0;
        memtoReg_out   <= 1'b0;
        branch_out     <= 1'b0;

    end

    else if (flush) begin

        // Insert NOP (bubble)

        pc_out         <= 32'b0;
        pc4_out        <= 32'b0;
        rs1_data_out   <= 32'b0;
        rs2_data_out   <= 32'b0;
        imm_out        <= 32'b0;

        rs1_out        <= 5'b0;
        rs2_out        <= 5'b0;
        rd_out         <= 5'b0;

        regWrite_out   <= 1'b0;
        memRead_out    <= 1'b0;
        memWrite_out   <= 1'b0;
        aluSrc_out     <= 1'b0;
        aluControl_out <= 4'b0;
        memtoReg_out   <= 1'b0;
        branch_out     <= 1'b0;

    end

    else if (enable) begin

        // Data
        pc_out         <= pc_in;
        pc4_out        <= pc4_in;
        rs1_data_out   <= rs1_data_in;
        rs2_data_out   <= rs2_data_in;
        imm_out        <= imm_in;

        rs1_out        <= rs1_in;
        rs2_out        <= rs2_in;
        rd_out         <= rd_in;

        // Control
        regWrite_out   <= regWrite_in;
        memRead_out    <= memRead_in;
        memWrite_out   <= memWrite_in;
        aluSrc_out     <= aluSrc_in;
        aluControl_out <= aluControl_in;
        memtoReg_out   <= memtoReg_in;
        branch_out     <= branch_in;

    end

    // If enable = 0, hold previous values (stall)

end

endmodule