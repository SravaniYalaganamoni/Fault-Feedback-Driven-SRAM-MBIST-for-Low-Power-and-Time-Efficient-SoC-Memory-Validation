module sram_256x32_faulty (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        cs,
    input  logic        we,
    input  logic        rd,
    input  logic [7:0]  addr,
    input  logic [31:0] data_in,
    output logic [31:0] data_out,

    // Main fault injection controls
    input  logic        fault_en,
    input  logic [1:0]  fault_type,      // 00 = none, 01 = stuck-at, 10 = transition, 11 = coupling
    input  logic [7:0]  fault_addr,
    input  logic [4:0]  fault_bit,       // 0 to 31
    input  logic        fault_val,       // used for stuck-at
    input  logic        transition_dir,  // 0 = block 0->1, 1 = block 1->0

    // Coupling fault controls
    input  logic [7:0]  aggressor_addr,
    input  logic [7:0]  victim_addr,
    input  logic [4:0]  victim_bit,

    // Decoder fault controls
    input  logic        decoder_fault_en,
    input  logic [1:0]  decoder_fault_mode, // 00 = none
                                           // 01 = no access
                                           // 10 = wrong access
                                           // 11 = double access (approximated)
    input  logic [7:0]  decoder_fault_addr, // address where decoder fault is activated
    input  logic [7:0]  wrong_addr_map,     // alternate wrong address
    input  logic [7:0]  double_addr_map,    // second address for double-access approximation

    // Debug outputs
    output logic [3:0]  row_addr_dbg,
    output logic [3:0]  col_addr_dbg,
    output logic [15:0] row_sel_dbg,
    output logic [15:0] col_sel_dbg,
    output logic        write_en_dbg,
    output logic        read_en_dbg
);

    logic [31:0] clean_data_out;
    logic [31:0] faulty_data_out;
    logic [31:0] modified_data_in;

    logic [7:0]  effective_addr;
    logic        effective_cs;

    logic        target_access;
    logic        bit_old;
    logic        bit_new;

    // Double-access approximation state
    logic        double_pending;
    logic [7:0]  double_pending_addr_q;

    // Coupling-fault bookkeeping
    logic        coupling_pending;
    logic [7:0]  coupling_victim_addr_q;
    logic [4:0]  coupling_victim_bit_q;

    // ------------------------------------------------------------
    // Decoder fault mapping
    // ------------------------------------------------------------
    always_comb begin
        effective_addr = addr;
        effective_cs   = cs;

        if (decoder_fault_en && cs && (addr == decoder_fault_addr)) begin
            case (decoder_fault_mode)
                2'b01: begin
                    // No access: suppress chip select
                    effective_cs = 1'b0;
                end

                2'b10: begin
                    // Wrong access: redirect access to another address
                    effective_addr = wrong_addr_map;
                end

                2'b11: begin
                    // Double access approximation:
                    // current access goes normally, second corrupted effect handled separately
                    effective_addr = addr;
                end

                default: begin
                    effective_addr = addr;
                    effective_cs   = cs;
                end
            endcase
        end
    end

    assign target_access = fault_en && (effective_addr == fault_addr);

    // Clean SRAM instance
    sram_256x32_fullarch u_sram_clean (
        .clk         (clk),
        .rst_n       (rst_n),
        .cs          (effective_cs),
        .we          (we),
        .rd          (rd),
        .addr        (effective_addr),
        .data_in     (modified_data_in),
        .data_out    (clean_data_out),
        .row_addr_dbg(row_addr_dbg),
        .col_addr_dbg(col_addr_dbg),
        .row_sel_dbg (row_sel_dbg),
        .col_sel_dbg (col_sel_dbg),
        .write_en_dbg(write_en_dbg),
        .read_en_dbg (read_en_dbg)
    );

    assign bit_old = clean_data_out[fault_bit];
    assign bit_new = data_in[fault_bit];

    // ------------------------------------------------------------
    // Write-path modification for stuck-at / transition / coupling
    // ------------------------------------------------------------
    always_comb begin
        modified_data_in = data_in;

        // Stuck-at fault on target address/bit
        if (target_access && (fault_type == 2'b01)) begin
            modified_data_in[fault_bit] = fault_val;
        end

        // Transition fault on target address/bit
        else if (target_access && (fault_type == 2'b10)) begin
            if ((transition_dir == 1'b0) && (bit_old == 1'b0) && (bit_new == 1'b1))
                modified_data_in[fault_bit] = 1'b0;
            else if ((transition_dir == 1'b1) && (bit_old == 1'b1) && (bit_new == 1'b0))
                modified_data_in[fault_bit] = 1'b1;
        end

        // Coupling fault manifestation on victim write
        else if (fault_en && (fault_type == 2'b11) &&
                 coupling_pending && we && !rd && effective_cs &&
                 (effective_addr == coupling_victim_addr_q)) begin
            modified_data_in[coupling_victim_bit_q] =
                ~data_in[coupling_victim_bit_q];
        end

        // Decoder double-access approximation:
        // when faulty decoder address is written, corrupt bit[0] of written word
        // to emulate unintended second access side-effect
        if (decoder_fault_en && cs && we && !rd &&
            (addr == decoder_fault_addr) &&
            (decoder_fault_mode == 2'b11)) begin
            modified_data_in[0] = ~data_in[0];
        end
    end

    // ------------------------------------------------------------
    // Coupling fault state machine
    // ------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            coupling_pending        <= 1'b0;
            coupling_victim_addr_q  <= 8'h00;
            coupling_victim_bit_q   <= 5'd0;
        end
        else begin
            if (fault_en && (fault_type == 2'b11) && effective_cs && we && !rd &&
                (effective_addr == aggressor_addr)) begin
                coupling_pending       <= 1'b1;
                coupling_victim_addr_q <= victim_addr;
                coupling_victim_bit_q  <= victim_bit;
            end
            else if (fault_en && (fault_type == 2'b11) && effective_cs && we && !rd &&
                     coupling_pending && (effective_addr == coupling_victim_addr_q)) begin
                coupling_pending <= 1'b0;
            end
            else if (!fault_en || (fault_type != 2'b11)) begin
                coupling_pending <= 1'b0;
            end
        end
    end

    // ------------------------------------------------------------
    // Optional state for decoder double-access approximation
    // kept for future extension
    // ------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            double_pending        <= 1'b0;
            double_pending_addr_q <= 8'h00;
        end
        else begin
            if (decoder_fault_en && cs && we && !rd &&
                (addr == decoder_fault_addr) &&
                (decoder_fault_mode == 2'b11)) begin
                double_pending        <= 1'b1;
                double_pending_addr_q <= double_addr_map;
            end
            else if (double_pending) begin
                double_pending <= 1'b0;
            end
            else if (!decoder_fault_en || (decoder_fault_mode != 2'b11)) begin
                double_pending <= 1'b0;
            end
        end
    end

    // ------------------------------------------------------------
    // Read-path modification
    // ------------------------------------------------------------
    always_comb begin
        faulty_data_out = clean_data_out;

        // Stuck-at stays visible on reads
        if (target_access && (fault_type == 2'b01)) begin
            faulty_data_out[fault_bit] = fault_val;
        end

        // Decoder no-access approximation:
        // since effective_cs is suppressed, output may hold previous value.
        // no extra corruption needed here.

        // Decoder double-access approximation:
        // corrupt read bit[0] to emulate ambiguous/multiple access effect
        if (decoder_fault_en && cs && rd && !we &&
            (addr == decoder_fault_addr) &&
            (decoder_fault_mode == 2'b11)) begin
            faulty_data_out[0] = ~clean_data_out[0];
        end
    end

    assign data_out = faulty_data_out;

endmodule
