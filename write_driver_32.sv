module write_driver_32 (
    input  logic        write_en,
    input  logic [31:0] data_in,
    output logic [31:0] write_bus
);

always_comb begin
    if (write_en)
        write_bus = data_in;
    else
        write_bus = 32'h00000000;
end

endmodule
