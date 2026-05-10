module instruction_decoder#(parameter int WORD_LEN = 32) (
    input  logic [WORD_LEN-1:0] instr,
    output alu_src_e            alu_src,
    output alu_select_e         alu_opcode,
    output logic                is_valid_instruction,
    output cpu_action_t         cpu_action,
    output mem_size_e           mem_size,
    output logic [WORD_LEN-1:0] immediate
);
    import rv32e_pkg::*;

    localparam logic [6:0] OPCODE_LUI    = 7'b0110111;
    localparam logic [6:0] OPCODE_AUIPC  = 7'b0010111;
    localparam logic [6:0] OPCODE_JAL    = 7'b1101111;
    localparam logic [6:0] OPCODE_JALR   = 7'b1100111;
    localparam logic [6:0] OPCODE_BRANCH = 7'b1100011;
    localparam logic [6:0] OPCODE_LOAD   = 7'b0000011;
    localparam logic [6:0] OPCODE_STORE  = 7'b0100011;
    localparam logic [6:0] OPCODE_OP_IMM = 7'b0010011;
    localparam logic [6:0] OPCODE_OP     = 7'b0110011;
    localparam logic [6:0] OPCODE_FENCE  = 7'b0001111;
    localparam logic [6:0] OPCODE_SYSTEM = 7'b1110011;

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instr[6:0];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];

    logic [WORD_LEN-1:0] imm_i, imm_s, imm_b, imm_u, imm_j;

    assign imm_i = {{20{instr[31]}}, instr[31:20]};
    assign imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    assign imm_b = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
    assign imm_u = {instr[31:12], 12'b0};
    assign imm_j = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

    always_comb begin
        alu_src               = DATA_FROM_REGISTER;
        alu_opcode            = ALU_OP_UNKNOWN;
        is_valid_instruction  = 1'b1;
        cpu_action            = '{
            write_register: 1'b0,
            read_memory:    1'b0,
            write_memory:   1'b0,
            branch:         1'b0,
            jump:           1'b0
        };
        mem_size    = BYTE;
        immediate   = '0;

        case (opcode)
            OPCODE_OP: begin
                alu_src = DATA_FROM_REGISTER;
                cpu_action.write_register = 1'b1;

                case (funct3)
                    3'b000: alu_opcode = (funct7 == 7'b0100000) ? OP_SUB : OP_ADD;
                    3'b001: alu_opcode = OP_SLL;
                    3'b100: alu_opcode = OP_XOR;
                    3'b101: alu_opcode = (funct7 == 7'b0100000) ? OP_SRA : OP_SRL;
                    3'b110: alu_opcode = OP_OR;
                    3'b111: alu_opcode = OP_AND;
                    default: begin
                        alu_opcode = ALU_OP_UNKNOWN;
                        is_valid_instruction = 1'b0;
                    end
                endcase
            end

            OPCODE_OP_IMM: begin
                alu_src = DATA_FROM_IMM;
                cpu_action.write_register = 1'b1;
                if (funct3 == 3'b001 || funct3 == 3'b101)
                    immediate = {27'b0, instr[24:20]};
                else
                    immediate = imm_i;

                case (funct3)
                    3'b000: alu_opcode = OP_ADD;
                    3'b100: alu_opcode = OP_XOR;
                    3'b110: alu_opcode = OP_OR;
                    3'b111: alu_opcode = OP_AND;
                    3'b001: alu_opcode = OP_SLL;
                    3'b101: alu_opcode = (funct7 == 7'b0100000) ? OP_SRA : OP_SRL;
                    default: begin
                        alu_opcode = ALU_OP_UNKNOWN;
                        is_valid_instruction = 1'b0;
                    end
                endcase
            end

            OPCODE_LOAD: begin
                cpu_action.write_register = 1'b1;
                cpu_action.read_memory = 1'b1;
                alu_src = DATA_FROM_IMM;
                alu_opcode = OP_ADD;
                immediate = imm_i;
                mem_size = mem_size_e'(funct3);
            end

            OPCODE_STORE: begin
                cpu_action.write_memory = 1'b1;
                alu_src = DATA_FROM_IMM;
                alu_opcode = OP_ADD;
                immediate = imm_s;
                mem_size = mem_size_e'(funct3);
            end

            OPCODE_LUI: begin
                alu_src = DATA_FROM_IMM;
                alu_opcode = OP_ADD;
                cpu_action.write_register = 1'b1;
                immediate = imm_u;
            end

            OPCODE_AUIPC: begin
                alu_src = DATA_FROM_PC;
                alu_opcode = OP_ADD;
                cpu_action.write_register = 1'b1;
                immediate = imm_u;
            end

            OPCODE_JAL: begin
                cpu_action.jump = 1'b1;
                cpu_action.write_register = 1'b1;
                alu_src = DATA_FROM_PC;
                alu_opcode = OP_ADD;
                immediate = imm_j;
            end

            OPCODE_JALR: begin
                cpu_action.jump = 1'b1;
                cpu_action.write_register = 1'b1;
                alu_src = DATA_FROM_IMM;
                alu_opcode = OP_ADD;
                immediate = imm_i;
            end

            OPCODE_BRANCH: begin
                cpu_action.branch = 1'b1;
                alu_src = DATA_FROM_REGISTER;
                alu_opcode = OP_ADD;
                immediate = imm_b;
            end

            OPCODE_FENCE: begin
                // FENCE/FENCE.I — как NOP
                cpu_action.write_register = 1'b1;
                alu_opcode = OP_ADD;
            end

            OPCODE_SYSTEM: begin
                // ECALL/EBREAK/CSR*
                is_valid_instruction = 1'b0;
            end

            default: begin
                is_valid_instruction = 1'b0;
            end
        endcase
    end
endmodule
