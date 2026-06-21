module column_decoder_4to16 (
    input  logic       en,
    input  logic [3:0] addr,
    output logic [15:0] col_sel
);

always_comb begin
    col_sel = 16'b0;
    if (en)
        col_sel[addr] = 1'b1;
end

endmodule
