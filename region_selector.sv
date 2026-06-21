module region_selector (
    input  logic [15:0] region_fault_map,
    output logic        valid,
    output logic [3:0]  region_idx
);

    always_comb begin
        valid      = 1'b0;
        region_idx = 4'd0;

        if (region_fault_map[0]) begin
            valid      = 1'b1;
            region_idx = 4'd0;
        end
        else if (region_fault_map[1]) begin
            valid      = 1'b1;
            region_idx = 4'd1;
        end
        else if (region_fault_map[2]) begin
            valid      = 1'b1;
            region_idx = 4'd2;
        end
        else if (region_fault_map[3]) begin
            valid      = 1'b1;
            region_idx = 4'd3;
        end
        else if (region_fault_map[4]) begin
            valid      = 1'b1;
            region_idx = 4'd4;
        end
        else if (region_fault_map[5]) begin
            valid      = 1'b1;
            region_idx = 4'd5;
        end
        else if (region_fault_map[6]) begin
            valid      = 1'b1;
            region_idx = 4'd6;
        end
        else if (region_fault_map[7]) begin
            valid      = 1'b1;
            region_idx = 4'd7;
        end
        else if (region_fault_map[8]) begin
            valid      = 1'b1;
            region_idx = 4'd8;
        end
        else if (region_fault_map[9]) begin
            valid      = 1'b1;
            region_idx = 4'd9;
        end
        else if (region_fault_map[10]) begin
            valid      = 1'b1;
            region_idx = 4'd10;
        end
        else if (region_fault_map[11]) begin
            valid      = 1'b1;
            region_idx = 4'd11;
        end
        else if (region_fault_map[12]) begin
            valid      = 1'b1;
            region_idx = 4'd12;
        end
        else if (region_fault_map[13]) begin
            valid      = 1'b1;
            region_idx = 4'd13;
        end
        else if (region_fault_map[14]) begin
            valid      = 1'b1;
            region_idx = 4'd14;
        end
        else if (region_fault_map[15]) begin
            valid      = 1'b1;
            region_idx = 4'd15;
        end
    end

endmodule
