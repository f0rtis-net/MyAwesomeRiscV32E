module tb_alu;
    import rv32e_pkg::*;

    logic [31:0] a, b, result;
    alu_select_e opcode;
    int errors = 0;

    alu #(.WORD_LEN(32)) dut (
        .a      (a),
        .b      (b),
        .opcode (opcode),
        .result (result)
    );

    task automatic check(
        input string         name,
        input alu_select_e   op,
        input logic [31:0]   in_a,
        input logic [31:0]   in_b,
        input logic [31:0]   expected
    );
        a = in_a; b = in_b; opcode = op;
        #1;
        if (result !== expected) begin
            $error("[%s] a=0x%08h b=0x%08h: got 0x%08h, expected 0x%08h",
                   name, in_a, in_b, result, expected);
            errors++;
        end
    endtask

    initial begin
        $display("=== ALU tests ===");

        // ADD
        check("ADD basic",     OP_ADD, 32'd5,        32'd7,         32'd12);
        check("ADD zero",      OP_ADD, 32'd0,        32'd0,         32'd0);
        check("ADD overflow",  OP_ADD, 32'hFFFFFFFF, 32'd1,         32'd0);
        check("ADD negative",  OP_ADD, -32'sd5,      32'sd3,        -32'sd2);
        $display("ADD PASSED");

        // SUB
        check("SUB basic",     OP_SUB, 32'd10,       32'd3,         32'd7);
        check("SUB zero",      OP_SUB, 32'd5,        32'd5,         32'd0);
        check("SUB negative",  OP_SUB, 32'd3,        32'd10,        -32'sd7);
        $display("SUB PASSED");

        // bitwise
        check("AND",           OP_AND, 32'hF0F0F0F0, 32'h0FF00FF0,  32'h00F000F0);
        check("OR",            OP_OR,  32'hF0F0F0F0, 32'h0F0F0F0F,  32'hFFFFFFFF);
        check("XOR same",      OP_XOR, 32'hDEADBEEF, 32'hDEADBEEF,  32'h0);
        check("XOR diff",      OP_XOR, 32'hF0F0F0F0, 32'h0F0F0F0F,  32'hFFFFFFFF);
        $display("BITWISE PASSED");

        check("SLL by 4",      OP_SLL, 32'h00000001, 32'd4,         32'h00000010);
        check("SLL mask",      OP_SLL, 32'h00000001, 32'd33,        32'h00000002);
        check("SRL by 4",      OP_SRL, 32'h80000000, 32'd4,         32'h08000000);
        check("SRA neg",       OP_SRA, 32'h80000000, 32'd4,         32'hF8000000);
        check("SRA pos",       OP_SRA, 32'h40000000, 32'd4,         32'h04000000);
        check("SRA -1",        OP_SRA, 32'hFFFFFFFF, 32'd1,         32'hFFFFFFFF);
        $display("SHIFT PASSED");

        if (errors == 0) begin
            $display("=== ALL TESTS PASSED ===");
        end else begin
            $display("=== %0d TESTS FAILED ===", errors);
        end
        $finish;
    end

endmodule
