module Mux3to1(

    input [1:0] sel,

    input [31:0] s0,
    input [31:0] s1,
    input [31:0] s2,

    output reg [31:0] out

);

always @(*) begin
    case(sel)
        2'b00: out = s0;
        2'b01: out = s1;
        2'b10: out = s2;
        default: out = s0;
    endcase
end

endmodule