module alu
    import rv32e_pkg::*;
#(parameter int WORD_LEN = 32) (
    output logic [WORD_LEN-1:0] result,

    input logic [WORD_LEN-1:0] a,
    input logic [WORD_LEN-1:0] b,

    input alu_select_e opcode
);

    always_comb
    begin
        case (opcode)
            OP_ADD: result = a + b;
            OP_SUB: result = a - b;
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_SLL: result = a << b[4:0];
            OP_SRL: result = a >> b[4:0];
            OP_SRA: result = $signed(a) >>> $signed(b[4:0]);
            default: result = {WORD_LEN{1'b0}};
        endcase
    end

endmodule
