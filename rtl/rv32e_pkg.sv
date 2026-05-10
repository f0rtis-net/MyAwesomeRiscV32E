package rv32e_pkg;

parameter int IMM_SELECTOR_LEN = 3;
typedef enum logic[IMM_SELECTOR_LEN-1:0]{
    IMM_B_TYPE,
    IMM_S_TYPE,
    IMM_U_TYPE,
    IMM_I_TYPE,
    IMM_J_TYPE,
    IMM_UNKNOWN
} imm_select_e;

parameter int ALU_SELECTOR_LEN = 4;
typedef enum logic[ALU_SELECTOR_LEN-1:0]{
    OP_ADD,
    OP_SUB,
    OP_AND,
    OP_OR,
    OP_XOR,
    OP_SLL,
    OP_SRL,
    OP_SRA,
    ALU_OP_UNKNOWN
} alu_select_e;

parameter int CMP_SELECTOR_LEN = 3;
typedef enum logic[CMP_SELECTOR_LEN-1:0]{
    OP_BEQ,
    OP_BNE,
    OP_BLT,
    OP_BGE,
    OP_BLTU,
    OP_BGEU,
    CMP_OP_UNKNOWN
} cmp_select_e;

typedef enum logic[1:0]{
    DATA_FROM_REGISTER,
    DATA_FROM_IMM,
    DATA_FROM_PC
} alu_src_e;

typedef struct packed {
    logic write_register;
    logic read_memory;
    logic write_memory;
    logic branch;
    logic jump;
} cpu_action_t;

typedef enum logic [2:0] {
    BYTE               = 3'b000,
    HALF_WORD          = 3'b001,
    WORD               = 3'b010,
    BYTE_UNSIGNED      = 3'b100,
    HALF_WORD_UNSIGNED = 3'b101
} mem_size_e;

endpackage
