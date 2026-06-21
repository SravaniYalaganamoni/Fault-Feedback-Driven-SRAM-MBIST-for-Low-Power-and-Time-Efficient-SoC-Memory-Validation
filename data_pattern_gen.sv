module data_pattern_gen (
    input  logic [1:0]  pattern_sel,
    output logic [31:0] pattern_out
);

    always_comb begin
        case (pattern_sel)
            2'b00: pattern_out = 32'h00000000;
            2'b01: pattern_out = 32'hFFFFFFFF;
            2'b10: pattern_out = 32'hAAAAAAAA;
            2'b11: pattern_out = 32'h55555555;
            default: pattern_out = 32'h00000000;
        endcase
    end

endmodule
