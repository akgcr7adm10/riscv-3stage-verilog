module fetch_stage (
    input wire clk,
    input wire rst,
    input wire [31:0] pc_next,       // Will come from execute stage later (for jumps/branches)
    output wire [31:0] pc_current,   // Current PC address
    output wire [31:0] instruction   // Fetched instruction to send to Decode stage
);

    // Internal wire for PC + 4 (combinational link)
    wire [31:0] pc_plus_4;

    // Instantiate Module 1: Program Counter
    pc pc_inst (
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc_current(pc_current)
    );

    // Instantiate Module 2: PC Adder (pc + 4)
    pc_adder pc_add_inst (
        .pc_current(pc_current),
        .pc_plus_4(pc_plus_4)
    );

    // Instantiate Module 3: Instruction Memory
    instruction_memory imem_inst (
        .addr(pc_current),
        .instr(instruction)
    );

endmodule