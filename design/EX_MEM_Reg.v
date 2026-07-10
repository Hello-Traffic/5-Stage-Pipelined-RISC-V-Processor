module EX_MEM_Reg(
    input clk,
    input rst,
    input enable,
    input flush,

    //========================
    // Data Signals
    //========================
    input  [31:0] alu_result_in,
    input  [31:0] write_data_in,
    input  [31:0] pc4_in,
    input  [4:0]  rd_in,

    //========================
    // Control Signals
    //========================
    input         memRead_in,
    input         memWrite_in,
    input         regWrite_in,
    input         memtoReg_in,

    //========================
    // Outputs
    //========================
    output reg [31:0] alu_result_out,
    output reg [31:0] write_data_out,
    output reg [31:0] pc4_out,
    output reg [4:0]  rd_out,

    output reg        memRead_out,
    output reg        memWrite_out,
    output reg        regWrite_out,
    output reg        memtoReg_out
);

always @(posedge clk) begin

    if (rst) begin

        // Data
        alu_result_out <= 32'b0;
        write_data_out <= 32'b0;
        pc4_out        <= 32'b0;
        rd_out         <= 5'b0;

        // Control
        memRead_out    <= 1'b0;
        memWrite_out   <= 1'b0;
        regWrite_out   <= 1'b0;
        memtoReg_out   <= 1'b0;

    end

    else if (flush) begin

        // Insert Bubble (NOP)

        alu_result_out <= 32'b0;
        write_data_out <= 32'b0;
        pc4_out        <= 32'b0;
        rd_out         <= 5'b0;

        memRead_out    <= 1'b0;
        memWrite_out   <= 1'b0;
        regWrite_out   <= 1'b0;
        memtoReg_out   <= 1'b0;

    end

    else if (enable) begin

        // Data
        alu_result_out <= alu_result_in;
        write_data_out <= write_data_in;
        pc4_out        <= pc4_in;
        rd_out         <= rd_in;

        // Control
        memRead_out    <= memRead_in;
        memWrite_out   <= memWrite_in;
        regWrite_out   <= regWrite_in;
        memtoReg_out   <= memtoReg_in;

    end

    // If enable = 0, hold previous values (stall)

end

    
endmodule