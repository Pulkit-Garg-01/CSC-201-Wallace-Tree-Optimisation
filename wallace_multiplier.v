// ============================================================================
// 16-bit Pipelined Wallace Tree Multiplier
// ============================================================================
// Architecture: 3-stage pipeline
//   Stage 1: Partial product generation (16 partial products)
//   Stage 2: Wallace tree reduction using 4-to-2 compressors (3 levels)
//   Stage 3: Final addition using 32-bit CLA
// Pipeline depth: 6 clock cycles total
// ============================================================================




module compressor_4to2(
    input  wire [31:0] in1,
    input  wire [31:0] in2,
    input  wire [31:0] in3,
    input  wire [31:0] in4,
    output wire [31:0] sum_out,
    output wire [31:0] carry_out
);
    wire [31:0] xor_12;
    wire [31:0] and_12, and_13, and_23;
    wire [31:0] temp_sum1, temp_carry1;
    wire [31:0] shifted_carry1;
    wire [31:0] temp_sum2, temp_carry2;
    
    // Stage 1: Process first two inputs
    assign xor_12 = in1 ^ in2;
    assign and_12 = in1 & in2;
    assign and_13 = in1 & in3;
    assign and_23 = in2 & in3;
    
    assign temp_sum1 = xor_12 ^ in3;
    assign temp_carry1 = and_12 | and_13 | and_23;
    
    assign shifted_carry1 = temp_carry1 << 1;
    
    assign temp_sum2 = temp_sum1 ^ in4 ^ shifted_carry1;
    assign temp_carry2 = (temp_sum1 & in4) | (temp_sum1 & shifted_carry1) | (in4 & shifted_carry1);
    
    assign sum_out = temp_sum2;
    assign carry_out = temp_carry2 << 1;
endmodule

// Main Wallace Tree Multiplier Module
module wallace_multiplier_16bit(
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] multiplicand,
    input  wire [15:0] multiplier,
    output reg  [31:0] result
);
    // ========================================================================
    // STAGE 1: Partial Product Generation
    // ========================================================================
    // Generate 16 partial products by ANDing each multiplier bit with
    // multiplicand and shifting appropriately
    wire bit_products [15:0][15:0];
    wire [31:0] partial_prod [15:0];
    
    genvar row_idx, col_idx;
    generate
        for (row_idx = 0; row_idx < 16; row_idx = row_idx + 1) begin : BIT_PRODUCT_GEN
            for (col_idx = 0; col_idx < 16; col_idx = col_idx + 1) begin : BIT_AND
                assign bit_products[row_idx][col_idx] = multiplicand[col_idx] & multiplier[row_idx];
            end
        end
        
        for (row_idx = 0; row_idx < 16; row_idx = row_idx + 1) begin : PARTIAL_PROD_GEN
            wire [31:0] extended_row;
            wire [15:0] row_bits;
            genvar bit_idx;
            for (bit_idx = 0; bit_idx < 16; bit_idx = bit_idx + 1) begin : ROW_BITS
                assign row_bits[bit_idx] = bit_products[row_idx][bit_idx];
            end
            assign extended_row = {16'b0, row_bits};
            assign partial_prod[row_idx] = extended_row << row_idx;
        end
    endgenerate

    reg [31:0] partial_prod_reg [15:0];
    integer reg_idx;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (reg_idx = 0; reg_idx < 16; reg_idx = reg_idx + 1)
                partial_prod_reg[reg_idx] <= 32'd0;
        end else begin
            for (reg_idx = 0; reg_idx < 16; reg_idx = reg_idx + 1)
                partial_prod_reg[reg_idx] <= partial_prod[reg_idx];
        end
    end

    // ========================================================================
    // STAGE 2: Wallace Tree Reduction (3 levels of compression)
    // ========================================================================
    // Level 1: Compress 16 partial products into 8 (using 4 compressors)
    wire [31:0] stage1_sum [3:0];
    wire [31:0] stage1_carry [3:0];

    genvar comp_idx;
    generate
        for (comp_idx = 0; comp_idx < 4; comp_idx = comp_idx + 1) begin : LEVEL1_COMPRESS
            compressor_4to2 comp_l1 (
                .in1(partial_prod_reg[comp_idx*4]),
                .in2(partial_prod_reg[comp_idx*4+1]),
                .in3(partial_prod_reg[comp_idx*4+2]),
                .in4(partial_prod_reg[comp_idx*4+3]),
                .sum_out(stage1_sum[comp_idx]),
                .carry_out(stage1_carry[comp_idx])
            );
        end
    endgenerate

    reg [31:0] stage1_sum_reg [3:0];
    reg [31:0] stage1_carry_reg [3:0];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (reg_idx = 0; reg_idx < 4; reg_idx = reg_idx + 1) begin
                stage1_sum_reg[reg_idx] <= 32'd0;
                stage1_carry_reg[reg_idx] <= 32'd0;
            end
        end else begin
            for (reg_idx = 0; reg_idx < 4; reg_idx = reg_idx + 1) begin
                stage1_sum_reg[reg_idx] <= stage1_sum[reg_idx];
                stage1_carry_reg[reg_idx] <= stage1_carry[reg_idx];
            end
        end
    end

    wire [31:0] stage2_sum [1:0];
    wire [31:0] stage2_carry [1:0];

    compressor_4to2 comp_l2_0 (
        .in1(stage1_sum_reg[0]),
        .in2(stage1_carry_reg[0]),
        .in3(stage1_sum_reg[1]),
        .in4(stage1_carry_reg[1]),
        .sum_out(stage2_sum[0]),
        .carry_out(stage2_carry[0])
    );

    compressor_4to2 comp_l2_1 (
        .in1(stage1_sum_reg[2]),
        .in2(stage1_carry_reg[2]),
        .in3(stage1_sum_reg[3]),
        .in4(stage1_carry_reg[3]),
        .sum_out(stage2_sum[1]),
        .carry_out(stage2_carry[1])
    );

    reg [31:0] stage2_sum_reg [1:0];
    reg [31:0] stage2_carry_reg [1:0];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            stage2_sum_reg[0] <= 32'd0;
            stage2_sum_reg[1] <= 32'd0;
            stage2_carry_reg[0] <= 32'd0;
            stage2_carry_reg[1] <= 32'd0;
        end else begin
            stage2_sum_reg[0] <= stage2_sum[0];
            stage2_sum_reg[1] <= stage2_sum[1];
            stage2_carry_reg[0] <= stage2_carry[0];
            stage2_carry_reg[1] <= stage2_carry[1];
        end
    end

    wire [31:0] stage3_sum;
    wire [31:0] stage3_carry;
    compressor_4to2 comp_l3 (
        .in1(stage2_sum_reg[0]),
        .in2(stage2_carry_reg[0]),
        .in3(stage2_sum_reg[1]),
        .in4(stage2_carry_reg[1]),
        .sum_out(stage3_sum),
        .carry_out(stage3_carry)
    );

    reg [31:0] stage3_sum_reg;
    reg [31:0] stage3_carry_reg;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            stage3_sum_reg <= 32'd0;
            stage3_carry_reg <= 32'd0;
        end else begin
            stage3_sum_reg <= stage3_sum;
            stage3_carry_reg <= stage3_carry;
        end
    end

    // ========================================================================
    // STAGE 3: Final Addition
    // ========================================================================
    // Add the final sum and carry using 32-bit CLA to get the product
    wire [31:0] final_output;

//    carry_look_ahead_32bit cla_final (
//        .input_a(stage3_sum_reg),
//        .input_b(stage3_carry_reg),
//        .carry_in(1'b0),
//        .sum_out(final_output),
//        .carry_out()
//    );
        kogge_stone_32 ks_final (
            .input_a(stage3_sum_reg),
            .input_b(stage3_carry_reg),
            .carry_in(1'b0),
            .sum_out(final_output),
            .carry_out()
        );

    
    // Pipeline register for final result
    always @(posedge clk or posedge rst) begin
        if (rst)
            result <= 32'd0;
        else
            result <= final_output;
    end
endmodule
