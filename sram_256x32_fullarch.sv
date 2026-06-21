module sram_256x32_fullarch (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        cs,
    input  logic        we,
    input  logic        rd,
    input  logic [7:0]  addr,
    input  logic [31:0] data_in,
    output logic [31:0] data_out,

    // Debug outputs
    output logic [3:0]  row_addr_dbg,
    output logic [3:0]  col_addr_dbg,
    output logic [15:0] row_sel_dbg,
    output logic [15:0] col_sel_dbg,
    output logic        write_en_dbg,
    output logic        read_en_dbg
);

    logic [3:0] row_addr;
    logic [3:0] col_addr;

    logic [15:0] row_sel;
    logic [15:0] col_sel;

    logic [31:0] write_bus;
    logic [31:0] read_bus;
    logic [31:0] sensed_data;

    logic write_en;
    logic read_en;

    assign row_addr = addr[7:4];
    assign col_addr = addr[3:0];

    assign write_en = cs & we & ~rd;
    assign read_en  = cs & rd & ~we;

    // Debug assignments
    assign row_addr_dbg = row_addr;
    assign col_addr_dbg = col_addr;
    assign row_sel_dbg  = row_sel;
    assign col_sel_dbg  = col_sel;
    assign write_en_dbg = write_en;
    assign read_en_dbg  = read_en;

    // Row decoder
    row_decoder_4to16 u_row_decoder (
        .en(cs),
        .addr(row_addr),
        .row_sel(row_sel)
    );

    // Column decoder
    column_decoder_4to16 u_col_decoder (
        .en(cs),
        .addr(col_addr),
        .col_sel(col_sel)
    );

    // Write driver
    write_driver_32 u_write_driver (
        .write_en(write_en),
        .data_in(data_in),
        .write_bus(write_bus)
    );

    // SRAM array
    sram_array_16x16x32 u_array (
        .clk(clk),
        .rst_n(rst_n),
        .write_en(write_en),
        .read_en(read_en),
        .row_sel(row_sel),
        .col_sel(col_sel),
        .write_bus(write_bus),
        .read_bus(read_bus)
    );

    // Sense amplifier
    sense_amp_32 u_sense_amp (
        .read_en(read_en),
        .cell_data(read_bus),
        .data_out(sensed_data)
    );

    // Registered read output
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            data_out <= 32'h00000000;
        else if (read_en)
            data_out <= sensed_data;
    end

endmodule
