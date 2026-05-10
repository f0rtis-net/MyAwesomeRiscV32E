module register_file #(
    parameter int unsigned WORD_LEN = 32,
    parameter int unsigned REG_NUM  = 16,
    localparam int unsigned REG_IDX_W = $clog2(REG_NUM)
) (
    input  logic                    clk,
    input  logic                    rst_n,

    input  logic [REG_IDX_W-1:0]    rs1_addr,
    output logic [WORD_LEN-1:0]     rs1_data,
    input  logic [REG_IDX_W-1:0]    rs2_addr,
    output logic [WORD_LEN-1:0]     rs2_data,

    input  logic                    we,
    input  logic [REG_IDX_W-1:0]    rd_addr,
    input  logic [WORD_LEN-1:0]     rd_data
);
    import rv32e_pkg::*;

    logic [WORD_LEN-1:0] regs [REG_NUM];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < REG_NUM; i++) regs[i] <= '0;
        end else if (we && rd_addr != '0) begin
            regs[rd_addr] <= rd_data;
        end
    end

    always_comb begin
        if (rs1_addr == '0) begin
            rs1_data = '0;
        end else if (we && rd_addr == rs1_addr && rd_addr != '0) begin
            rs1_data = rd_data;
        end else begin
            rs1_data = regs[rs1_addr];
        end

        if (rs2_addr == '0) begin
            rs2_data = '0;
        end else if (we && rd_addr == rs2_addr && rd_addr != '0) begin
            rs2_data = rd_data;
        end else begin
            rs2_data = regs[rs2_addr];
        end
    end

endmodule
