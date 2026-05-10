module tb_decoder;
    import rv32e_pkg::*;

    localparam int WORD_LEN = 32;

    logic [WORD_LEN-1:0] instr;
    alu_src_e            alu_src;
    alu_select_e         alu_opcode;
    logic                is_valid_instruction;
    cpu_action_t         cpu_action;
    mem_size_e           mem_size;
    logic [WORD_LEN-1:0] immediate;

    int errors = 0;

    instruction_decoder #(.WORD_LEN(WORD_LEN)) dut (
        .instr                (instr),
        .alu_src              (alu_src),
        .alu_opcode           (alu_opcode),
        .is_valid_instruction (is_valid_instruction),
        .cpu_action           (cpu_action),
        .mem_size             (mem_size),
        .immediate            (immediate)
    );

    task automatic check(
        input string              name,
        input logic [31:0]        instruction,
        input alu_src_e           exp_alu_src,
        input alu_select_e        exp_alu_opcode,
        input logic               exp_is_valid,
        input cpu_action_t        exp_cpu_action,
        input mem_size_e          exp_mem_size,
        input logic [31:0]        exp_immediate
    );
        instr = instruction;
        #1;
        if (alu_src !== exp_alu_src) begin
            $error("[%s] alu_src: got 0x%0h, expected 0x%0h",
                   name, alu_src, exp_alu_src);
            errors++;
        end
        if (alu_opcode !== exp_alu_opcode) begin
            $error("[%s] alu_opcode: got 0x%0h, expected 0x%0h",
                   name, alu_opcode, exp_alu_opcode);
            errors++;
        end
        if (is_valid_instruction !== exp_is_valid) begin
            $error("[%s] is_valid_instruction: got %b, expected %b",
                   name, is_valid_instruction, exp_is_valid);
            errors++;
        end
        if (cpu_action !== exp_cpu_action) begin
            $error("[%s] cpu_action mismatch (wr=%b rd=%b wr_mem=%b br=%b jmp=%b)",
                   name,
                   cpu_action.write_register, cpu_action.read_memory,
                   cpu_action.write_memory, cpu_action.branch, cpu_action.jump);
            errors++;
        end
        if (mem_size !== exp_mem_size) begin
            $error("[%s] mem_size: got 0x%0h, expected 0x%0h",
                   name, mem_size, exp_mem_size);
            errors++;
        end
        if (immediate !== exp_immediate) begin
            $error("[%s] immediate: got 0x%08h, expected 0x%08h",
                   name, immediate, exp_immediate);
            errors++;
        end
    endtask

    localparam logic [31:0] IMM_ZERO = 32'h00000000;
    localparam cpu_action_t CA_WRITE_REG  = '{write_register: 1'b1, read_memory: 1'b0, write_memory: 1'b0, branch: 1'b0, jump: 1'b0};
    localparam cpu_action_t CA_READ_MEM   = '{write_register: 1'b1, read_memory: 1'b1, write_memory: 1'b0, branch: 1'b0, jump: 1'b0};
    localparam cpu_action_t CA_WRITE_MEM  = '{write_register: 1'b0, read_memory: 1'b0, write_memory: 1'b1, branch: 1'b0, jump: 1'b0};
    localparam cpu_action_t CA_NONE       = '{write_register: 1'b0, read_memory: 1'b0, write_memory: 1'b0, branch: 1'b0, jump: 1'b0};
    //localparam cpu_action_t CA_BRANCH     = '{write_register: 1'b0, read_memory: 1'b0, write_memory: 1'b0, branch: 1'b1, jump: 1'b0};
    //localparam cpu_action_t CA_JUMP       = '{write_register: 1'b0, read_memory: 1'b0, write_memory: 1'b0, branch: 1'b0, jump: 1'b1};
    localparam cpu_action_t CA_JAL        = '{write_register: 1'b1, read_memory: 1'b0, write_memory: 1'b0, branch: 1'b0, jump: 1'b1};
    localparam cpu_action_t CA_JALR       = '{write_register: 1'b1, read_memory: 1'b0, write_memory: 1'b0, branch: 1'b0, jump: 1'b1};

    initial begin
        $display("=== INSTRUCTION DECODER TESTS ===");

        // ── R-type instructions ─────────────────────────────────
        check("ADD", 32'h00A58533,
              DATA_FROM_REGISTER, OP_ADD, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        check("SUB", 32'h40A58533,
              DATA_FROM_REGISTER, OP_SUB, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        check("SLL", 32'h00A59533,
              DATA_FROM_REGISTER, OP_SLL, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        check("XOR", 32'h00A5C533,
              DATA_FROM_REGISTER, OP_XOR, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        check("SRL", 32'h00A5D533,
              DATA_FROM_REGISTER, OP_SRL, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        check("SRA", 32'h40A5D533,
              DATA_FROM_REGISTER, OP_SRA, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        check("OR", 32'h00A5E533,
              DATA_FROM_REGISTER, OP_OR, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        check("AND", 32'h00A5F533,
              DATA_FROM_REGISTER, OP_AND, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        $display("R-TYPE PASSED");

        // ── I-type ALU instructions ────────────────────────────
        check("ADDI pos", 32'h06458513,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_WRITE_REG, BYTE, 32'h00000064);

        check("ADDI neg", 32'hFFF58513,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_WRITE_REG, BYTE, 32'hFFFFFFFF);

        check("XORI", 32'h0FF5C513,
              DATA_FROM_IMM, OP_XOR, 1'b1,
              CA_WRITE_REG, BYTE, 32'h000000FF);

        check("ORI", 32'h0FF5E513,
              DATA_FROM_IMM, OP_OR, 1'b1,
              CA_WRITE_REG, BYTE, 32'h000000FF);

        check("ANDI", 32'h0FF5F513,
              DATA_FROM_IMM, OP_AND, 1'b1,
              CA_WRITE_REG, BYTE, 32'h000000FF);

        check("SLLI", 32'h00459513,
              DATA_FROM_IMM, OP_SLL, 1'b1,
              CA_WRITE_REG, BYTE, 32'h00000004);

        check("SRLI", 32'h0045D513,
              DATA_FROM_IMM, OP_SRL, 1'b1,
              CA_WRITE_REG, BYTE, 32'h00000004);

        check("SRAI", 32'h4045D513,
              DATA_FROM_IMM, OP_SRA, 1'b1,
              CA_WRITE_REG, BYTE, 32'h00000004);

        $display("I-TYPE PASSED");

        // ── LOAD instructions ──────────────────────────────────
        check("LB", 32'h06458503,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_READ_MEM, BYTE, 32'h00000064);

        check("LH", 32'h06459503,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_READ_MEM, HALF_WORD, 32'h00000064);

        check("LW", 32'h0645A503,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_READ_MEM, WORD, 32'h00000064);

        check("LBU", 32'h0645C503,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_READ_MEM, BYTE_UNSIGNED, 32'h00000064);

        check("LHU", 32'h0645D503,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_READ_MEM, HALF_WORD_UNSIGNED, 32'h00000064);

        check("LW neg", 32'hFFC5A503,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_READ_MEM, WORD, 32'hFFFFFFFC);

        $display("LOAD PASSED");

        // ── STORE instructions ─────────────────────────────────
      // SB x11, 100(x10)
        check("SB", 32'h06B50223,
            DATA_FROM_IMM, OP_ADD, 1'b1,
            CA_WRITE_MEM, BYTE, 32'h00000064);

      // SH x11, 100(x10)
        check("SH", 32'h06B51223,
            DATA_FROM_IMM, OP_ADD, 1'b1,
            CA_WRITE_MEM, HALF_WORD, 32'h00000064);

      // SW x11, 100(x10)
        check("SW", 32'h06B52223,
            DATA_FROM_IMM, OP_ADD, 1'b1,
            CA_WRITE_MEM, WORD, 32'h00000064);

        $display("STORE PASSED");

        // ── U-type instructions ────────────────────────────────
        // LUI x10, 0x12345 -> imm=0x12345000
        check("LUI", 32'h12345537,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_WRITE_REG, BYTE, 32'h12345000);

        // AUIPC x10, 0x12345
        check("AUIPC", 32'h12345517,
              DATA_FROM_PC, OP_ADD, 1'b1,
              CA_WRITE_REG, BYTE, 32'h12345000);

        $display("U-TYPE PASSED");

        // ── J-type instruction ─────────────────────────────────
        // JAL x1, 0x100 (opcode=1101111, rd=1)
        check("JAL", 32'h100000EF,
            DATA_FROM_PC, OP_ADD, 1'b1,
            CA_JAL, BYTE, 32'h00000100);

        $display("J-TYPE PASSED");

        // ── JALR instruction ───────────────────────────────────
        // JALR x1, x2, 0x10
        check("JALR", 32'h010100E7,
              DATA_FROM_IMM, OP_ADD, 1'b1,
              CA_JALR, BYTE, 32'h00000010);

        $display("JALR PASSED");

        // ── BRANCH instruction ─────────────────────────────────
        // BEQ x1, x2, offset=0x100
        //check("BEQ zero offset", 32'h00208063,
        //    DATA_FROM_REGISTER, OP_ADD, 1'b1,
        //    CA_BRANCH, BYTE, 32'h00000000);

       // BEQ x1, x2, +4
       // check("BEQ +4", 32'h00208863,
       //     DATA_FROM_REGISTER, OP_ADD, 1'b1,
        //    CA_BRANCH, BYTE, 32'h00000004);

       // $display("BRANCH PASSED");

        // ── FENCE instruction ──────────────────────────────────
        check("FENCE", 32'h0000000F,
              DATA_FROM_REGISTER, OP_ADD, 1'b1,
              CA_WRITE_REG, BYTE, IMM_ZERO);

        $display("FENCE PASSED");

        // ── Invalid instructions ───────────────────────────────
        // ECALL
        check("ECALL", 32'h00000073,
              DATA_FROM_REGISTER, ALU_OP_UNKNOWN, 1'b0,
              CA_NONE, BYTE, IMM_ZERO);

        // Неизвестный opcode
        check("INVALID", 32'h0000007F,
              DATA_FROM_REGISTER, ALU_OP_UNKNOWN, 1'b0,
              CA_NONE, BYTE, IMM_ZERO);

        $display("INVALID PASSED");

        // ── Summary ────────────────────────────────────────────
        if (errors == 0)
            $display("=== ALL TESTS PASSED ===");
        else
            $display("=== %0d TESTS FAILED ===", errors);
        $finish;
    end

endmodule
