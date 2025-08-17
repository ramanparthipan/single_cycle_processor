module tb_processor;

    reg clk;
    reg rst;
    
    // Wire up the processor
    wire [7:0] pc_out;
    reg [15:0] inst_in;
    wire [7:0] dmem_addr;
    wire dmem_wr_en;
    reg [7:0] dmem_rd_data;
    wire [7:0] dmem_wr_data;
    
    // Instantiate the DUT
    processor dut (
        .clk(clk),
        .rst(rst),
        .pc(pc_out),
        .instruction(inst_in),
        .alu_result(dmem_addr),
        .mem_write_en(dmem_wr_en),
        .mem_read_data(dmem_rd_data),
        .reg_data_to_mem(dmem_wr_data)
    );

    // Memory Models
    reg [15:0] inst_mem [0:255];
    reg [7:0] data_mem [0:255];

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        // 1. Load program into instruction memory
        inst_mem[0] = 16'h4405; // ADDI R1, R0, 5
        inst_mem[1] = 16'h480A; // ADDI R2, R0, 10
        inst_mem[2] = 16'h1D90; // ADD R3, R1, R2
        inst_mem[3] = 16'h6C2A; // SW R3, 42(R0)
        inst_mem[4] = 16'hF000; // HALT
        
        // 2. Reset the processor
        rst = 1;
        #10;
        rst = 0;

        // 3. Run for a few cycles and stop
        #100;

        // 4. Check the result
        if (data_mem[42] == 15) begin
            $display("SUCCESS: Memory[42] = %d", data_mem[42]);
        end else begin
            $display("FAILURE: Memory[42] = %d, Expected 15", data_mem[42]);
        end
        $finish;
    end

    // Memory behavior
    always @(*) begin
        inst_in = inst_mem[pc_out];
    end

    always @(posedge clk) begin
        if (dmem_wr_en) begin
            data_mem[dmem_addr] <= dmem_wr_data;
        end
        dmem_rd_data <= data_mem[dmem_addr]; // Read operation
    end

endmodule
