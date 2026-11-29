module decode_execute_stage (
    input wire clk,
    input wire rst,
    input wire [31:0] instruction,      // From Fetch Stage

    // Writeback inputs coming back from Stage 3 (Memory/Writeback)
    input wire wb_reg_write,
    input wire [4:0] wb_rd_addr,
    input wire [31:0] wb_rd_data,

    // Outputs heading forward to Stage 3 (Memory/Writeback)
    output wire [31:0] alu_result,
    output wire [31:0] rs2_data_out,    // Needed if instruction is Store Word (sw)
    output wire [4:0] rd_addr_out,      // Destination register carried forward
    output wire reg_write_out,
    output wire mem_write_out,
    output wire mem_to_reg_out,
    output wire zero_flag
);

    // 1. Slice the 32-bit instruction into standard RV32I fields
    wire [6:0] opcode   = instruction[6:0];
    wire [4:0] rd_addr  = instruction[11:7];
    wire [2:0] funct3   = instruction[14:12];
    wire [4:0] rs1_addr = instruction[19:15];
    wire [4:0] rs2_addr = instruction[24:20];
    wire [6:0] funct7   = instruction[31:25];

    // Pass destination register address forward to Stage 3
    assign rd_addr_out = rd_addr;

    // 2. Internal wires connecting Stage 2 submodules
    wire alu_src;
    wire [3:0] alu_control;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] imm_out;
    wire [31:0] alu_operand_b;

    assign rs2_data_out = rs2_data;

    // 3. Instantiate Control Unit
    control_unit ctrl_inst (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write_out),
        .alu_src(alu_src),
        .mem_write(mem_write_out),
        .mem_to_reg(mem_to_reg_out),
        .alu_control(alu_control)
    );

    // 4. Instantiate Register File
    register_file rf_inst (
        .clk(clk),
        .rst(rst),
        .we(wb_reg_write),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(wb_rd_addr),
        .rd_data(wb_rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // 5. Instantiate Immediate Generator
    imm_gen imm_inst (
        .instruction(instruction),
        .imm_out(imm_out)
    );

    // 6. ALU Source Multiplexer (0 = Register rs2, 1 = Immediate constant)
    assign alu_operand_b = (alu_src) ? imm_out : rs2_data;

    // 7. Instantiate ALU
    alu alu_inst (
        .operand_a(rs1_data),
        .operand_b(alu_operand_b),
        .alu_control(alu_control),
        .alu_result(alu_result),
        .zero_flag(zero_flag)
    );

endmodule