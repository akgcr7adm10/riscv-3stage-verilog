module memory_writeback_stage (
    input wire clk,
    input wire [31:0] alu_result,       // From Stage 2 ALU
    input wire [31:0] rs2_data,         // From Stage 2 Register File (for sw)
    input wire [4:0] rd_addr_in,        // Destination register address
    input wire reg_write_in,
    input wire mem_write_in,
    input wire mem_to_reg_in,

    // Outputs looping back to Stage 2 Register File
    output wire wb_reg_write,
    output wire [4:0] wb_rd_addr,
    output wire [31:0] wb_rd_data
);

    wire [31:0] mem_read_data;

    // Instantiate Data Memory
    data_memory dmem_inst (
        .clk(clk),
        .mem_write(mem_write_in),
        .addr(alu_result),
        .write_data(rs2_data),
        .read_data(mem_read_data)
    );

    // Writeback Multiplexer: 1 = Data Memory (lw), 0 = ALU Result (add/addi)
    assign wb_rd_data   = (mem_to_reg_in) ? mem_read_data : alu_result;
    assign wb_reg_write = reg_write_in;
    assign wb_rd_addr   = rd_addr_in;

endmodule