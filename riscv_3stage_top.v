module riscv_3stage_top (
    input wire clk,
    input wire rst,
    output wire [31:0] pc_debug,          // Exposes current PC for waveform observation
    output wire [31:0] alu_result_debug   // Exposes ALU output for waveform observation
);

    // =========================================================================
    // STAGE 1: INSTRUCTION FETCH (IF)
    // =========================================================================
    wire [31:0] pc_current;
    wire [31:0] pc_next;
    wire [31:0] if_instruction;

    // Sequential PC increment (+4 bytes per instruction)
    assign pc_next = pc_current + 32'd4;
    assign pc_debug = pc_current;

    fetch_stage stage1_if (
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc_current(pc_current),
        .instruction(if_instruction)
    );

    // =========================================================================
    // PIPELINE REGISTER 1: IF / ID-EX BOUNDARY
    // =========================================================================
    reg [31:0] id_ex_instruction;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            id_ex_instruction <= 32'h00000013; // NOP (addi x0, x0, 0)
        end else begin
            id_ex_instruction <= if_instruction;
        end
    end

    // =========================================================================
    // STAGE 2: DECODE & EXECUTE (ID/EX)
    // =========================================================================
    wire [31:0] ex_alu_result;
    wire [31:0] ex_rs2_data;
    wire [4:0]  ex_rd_addr;
    wire        ex_reg_write;
    wire        ex_mem_write;
    wire        ex_mem_to_reg;
    wire        ex_zero_flag;

    // Writeback wires coming back from Stage 3
    wire        wb_reg_write;
    wire [4:0]  wb_rd_addr;
    wire [31:0] wb_rd_data;

    assign alu_result_debug = ex_alu_result;

    decode_execute_stage stage2_id_ex (
        .clk(clk),
        .rst(rst),
        .instruction(id_ex_instruction),
        .wb_reg_write(wb_reg_write),
        .wb_rd_addr(wb_rd_addr),
        .wb_rd_data(wb_rd_data),
        .alu_result(ex_alu_result),
        .rs2_data_out(ex_rs2_data),
        .rd_addr_out(ex_rd_addr),
        .reg_write_out(ex_reg_write),
        .mem_write_out(ex_mem_write),
        .mem_to_reg_out(ex_mem_to_reg),
        .zero_flag(ex_zero_flag)
    );

    // =========================================================================
    // PIPELINE REGISTER 2: EX / MEM-WB BOUNDARY
    // =========================================================================
    reg [31:0] mem_wb_alu_result;
    reg [31:0] mem_wb_rs2_data;
    reg [4:0]  mem_wb_rd_addr;
    reg        mem_wb_reg_write;
    reg        mem_wb_mem_write;
    reg        mem_wb_mem_to_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            mem_wb_alu_result <= 32'd0;
            mem_wb_rs2_data   <= 32'd0;
            mem_wb_rd_addr    <= 5'd0;
            mem_wb_reg_write  <= 1'b0;
            mem_wb_mem_write  <= 1'b0;
            mem_wb_mem_to_reg <= 1'b0;
        end else begin
            mem_wb_alu_result <= ex_alu_result;
            mem_wb_rs2_data   <= ex_rs2_data;
            mem_wb_rd_addr    <= ex_rd_addr;
            mem_wb_reg_write  <= ex_reg_write;
            mem_wb_mem_write  <= ex_mem_write;
            mem_wb_mem_to_reg <= ex_mem_to_reg;
        end
    end

    // =========================================================================
    // STAGE 3: MEMORY & WRITEBACK (MEM/WB)
    // =========================================================================
    memory_writeback_stage stage3_mem_wb (
        .clk(clk),
        .alu_result(mem_wb_alu_result),
        .rs2_data(mem_wb_rs2_data),
        .rd_addr_in(mem_wb_rd_addr),
        .reg_write_in(mem_wb_reg_write),
        .mem_write_in(mem_wb_mem_write),
        .mem_to_reg_in(mem_wb_mem_to_reg),
        .wb_reg_write(wb_reg_write),
        .wb_rd_addr(wb_rd_addr),
        .wb_rd_data(wb_rd_data)
    );

endmodule