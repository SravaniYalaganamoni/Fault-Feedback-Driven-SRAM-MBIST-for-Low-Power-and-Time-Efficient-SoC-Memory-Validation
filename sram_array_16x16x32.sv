module sram_array_16x16x32 (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         write_en,
    input  logic         read_en,
    input  logic [15:0]  row_sel,
    input  logic [15:0]  col_sel,
    input  logic [31:0]  write_bus,
    output logic [31:0]  read_bus
);

    logic [31:0] mem [0:15][0:15];

    // Write operation
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int r = 0; r < 16; r++) begin
                for (int c = 0; c < 16; c++) begin
                    mem[r][c] <= 32'h00000000;
                end
            end
        end
        else if (write_en) begin
            for (int r = 0; r < 16; r++) begin
                for (int c = 0; c < 16; c++) begin
                    if (row_sel[r] && col_sel[c])
                        mem[r][c] <= write_bus;
                end
            end
        end
    end

    // Read operation
    always_comb begin
        read_bus = 32'h00000000;

        if (read_en) begin
            for (int r = 0; r < 16; r++) begin
                for (int c = 0; c < 16; c++) begin
                    if (row_sel[r] && col_sel[c])
                        read_bus = mem[r][c];
                end
            end
        end
    end

endmodule
