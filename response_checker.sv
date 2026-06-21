module response_checker (
    input  logic        check_en,
    input  logic [7:0]  addr_in,
    input  logic [31:0] expected_data,
    input  logic [31:0] actual_data,
    output logic        fail,
    output logic [7:0]  fail_addr,
    output logic [31:0] fail_expected,
    output logic [31:0] fail_actual
);

    always_comb begin
        fail          = 1'b0;
        fail_addr     = 8'h00;
        fail_expected = 32'h00000000;
        fail_actual   = 32'h00000000;

        if (check_en) begin
            if (actual_data !== expected_data) begin
                fail          = 1'b1;
                fail_addr     = addr_in;
                fail_expected = expected_data;
                fail_actual   = actual_data;
            end
        end
    end

endmodule
