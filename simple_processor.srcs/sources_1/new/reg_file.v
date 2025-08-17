module reg_file (
    input clk,
    input rst,
    input reg_write_en,
    input [1:0] read_addr1,
    input [1:0] read_addr2,
    input [1:0] write_addr,
    input [7:0] write_data,
    output [7:0] read_data1,
    output [7:0] read_data2
);

    reg [7:0] registers[0:3];

    // Read ports (combinational)
    assign read_data1 = registers[read_addr1];
    assign read_data2 = registers[read_addr2];

    // Write port (synchronous)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            registers[0] <= 8'h00;
            registers[1] <= 8'h00;
            registers[2] <= 8'h00;
            registers[3] <= 8'h00;
        end else if (reg_write_en) begin
            registers[write_addr] <= write_data;
        end
    end
endmodule