module processor (
    input clk,
    input rst,
    // Instruction Memory Interface
    output [7:0] pc,
    input [15:0] instruction,
    // Data Memory Interface
    output [7:0] alu_result,
    output mem_write_en,
    input [7:0] mem_read_data,
    output [7:0] reg_data_to_mem
);

    // Instruction decoding
    wire [3:0] opcode = instruction[15:12];
    wire [1:0] rd_addr = instruction[11:10];
    wire [1:0] rs1_addr = instruction[9:8];
    wire [1:0] rs2_addr = (mem_write_en) ? rd_addr : instruction[7:6];
    wire [7:0] imm = instruction[7:0];

    // Control signals
    wire reg_write_en, alu_src_b, mem_to_reg, branch;
    wire [2:0] alu_op;

    // Program Counter
    reg [7:0] pc_reg;
    wire [7:0] pc_next, pc_plus_1, pc_branch;
    
    assign pc = pc_reg;
    assign pc_plus_1 = pc_reg + 1;
    assign pc_branch = pc_reg + imm; // Note: simplified branch calculation

    // Datapath wires
    wire [7:0] reg_read_data1, reg_read_data2;
    wire [7:0] alu_input_b;
    wire [7:0] reg_write_data;
    wire zero_flag;

    // Instantiate Modules
    control_unit cu (opcode, reg_write_en, alu_src_b, mem_to_reg, mem_write_en, branch, alu_op);
    reg_file rf (clk, rst, reg_write_en, rs1_addr, rs2_addr, rd_addr, reg_write_data, reg_read_data1, reg_read_data2);
    alu al (reg_read_data1, alu_input_b, alu_op, alu_result, zero_flag);

    // Datapath Logic
    assign pc_next = (branch && zero_flag) ? pc_branch : pc_plus_1;
    assign alu_input_b = (alu_src_b) ? imm : reg_read_data2;
    assign reg_write_data = (mem_to_reg) ? mem_read_data : alu_result;
    assign reg_data_to_mem = reg_read_data2; // For SW instruction

    // PC Register
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_reg <= 8'h00;
        else
            pc_reg <= pc_next;
    end

endmodule

// Control Unit Logic
module control_unit (
    input [3:0] opcode,
    output reg reg_write_en, alu_src_b, mem_to_reg, mem_write_en, branch,
    output reg [2:0] alu_op
);
    always @(*) begin
        // Default values
        reg_write_en = 1'b0; alu_src_b = 1'b0; mem_to_reg = 1'b0;
        mem_write_en = 1'b0; branch = 1'b0; alu_op = 3'b000;

        case(opcode)
            4'b0001: begin // ADD
                reg_write_en = 1'b1;
                alu_op = 3'b001;
            end
            4'b0010: begin // SUB
                reg_write_en = 1'b1;
                alu_op = 3'b010;
            end
            4'b0011: begin // AND
                reg_write_en = 1'b1;
                alu_op = 3'b011;
            end
            4'b0100: begin // ADDI
                reg_write_en = 1'b1;
                alu_src_b = 1'b1;
                alu_op = 3'b001; // Uses ALU's ADD
            end
            4'b0101: begin // LW
                reg_write_en = 1'b1;
                mem_to_reg = 1'b1;
                alu_src_b = 1'b1;
                alu_op = 3'b001; // For address calculation
            end
            4'b0110: begin // SW
                mem_write_en = 1'b1;
                alu_src_b = 1'b1;
                alu_op = 3'b001; // For address calculation
            end
            4'b0111: begin // BEQ
                branch = 1'b1;
                alu_op = 3'b010; // Use SUB to check for equality (zero flag)
            end
            // HALT instruction will implicitly do nothing
        endcase
    end
endmodule