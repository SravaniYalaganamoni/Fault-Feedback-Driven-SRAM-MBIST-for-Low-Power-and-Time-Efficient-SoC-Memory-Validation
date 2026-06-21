module row_decoder_4to16 (
    input  logic       en,
    input  logic [3:0] addr,
    output logic [15:0] row_sel
);

always_comb begin
    row_sel = 16'b0;
    if (en)
        row_sel[addr] = 1'b1;
end

endmodule
