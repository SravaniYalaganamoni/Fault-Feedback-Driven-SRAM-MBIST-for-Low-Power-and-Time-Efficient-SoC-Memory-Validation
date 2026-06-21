module address_generator (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       start,
    input  logic       enable,
    input  logic       dir,         // 0 = up, 1 = down
    output logic [7:0] addr,
    output logic       first_addr,
    output logic       last_addr,
    output logic       done
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            addr <= 8'h00;
        end
        else if (start) begin
            if (dir == 1'b0)
                addr <= 8'h00;   // upward march starts at 0
            else
                addr <= 8'hFF;   // downward march starts at 255
        end
        else if (enable) begin
            if (dir == 1'b0)
                addr <= addr + 8'h01;
            else
                addr <= addr - 8'h01;
        end
    end

    always_comb begin
        first_addr = (addr == 8'h00);
        last_addr  = (addr == 8'hFF);

        if (dir == 1'b0)
            done = (addr == 8'hFF);
        else
            done = (addr == 8'h00);
    end

endmodule
