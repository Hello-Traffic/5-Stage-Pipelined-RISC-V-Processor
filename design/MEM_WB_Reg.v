module MEM_WB_Reg(
    input clk,
    input rst,
    input enable,
    input flush,

    //========================
    // Data Signals
    //========================
    input  [31:0] read_data_in,
    input  [31:0] alu_result_in,
    input  [31:0] pc4_in,
    input  [4:0]  rd_in,

    //========================
    // Control Signals
    //========================
    input         regWrite_in,
    input         memtoReg_in,

    //========================
    // Outputs
    //========================
    output reg [31:0] read_data_out,
    output reg [31:0] alu_result_out,
    output reg [31:0] pc4_out,
    output reg [4:0]  rd_out,

    output reg        regWrite_out,
    output reg        memtoReg_out
);

always @(posedge clk) begin

    if (rst) begin

        // Data
        read_data_out  <= 32'b0;
        alu_result_out <= 32'b0;
        pc4_out        <= 32'b0;
        rd_out         <= 5'b0;

        // Control
        regWrite_out   <= 1'b0;
        memtoReg_out   <= 1'b0;

    end

    else if (flush) begin

        // Insert Bubble (NOP)

        read_data_out  <= 32'b0;
        alu_result_out <= 32'b0;
        pc4_out        <= 32'b0;
        rd_out         <= 5'b0;

        regWrite_out   <= 1'b0;
        memtoReg_out   <= 1'b0;

    end

    else if (enable) begin

        // Data
        read_data_out  <= read_data_in;
        alu_result_out <= alu_result_in;
        pc4_out        <= pc4_in;
        rd_out         <= rd_in;

        // Control
        regWrite_out   <= regWrite_in;
        memtoReg_out   <= memtoReg_in;

    end

    // enable = 0 -> Hold previous values (stall)

end

endmodule