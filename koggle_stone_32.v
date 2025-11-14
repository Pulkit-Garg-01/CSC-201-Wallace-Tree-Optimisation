`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2025 20:01:31
// Design Name: 
// Module Name: koggle_stone_32
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// ============================================================================
// 32-bit Kogge-Stone Adder (drop-in replacement for CLA)
// ============================================================================
module kogge_stone_32 (
    input  wire [31:0] input_a,
    input  wire [31:0] input_b,
    input  wire        carry_in,   // you pass 1'b0 here
    output wire [31:0] sum_out,
    output wire        carry_out
);

    wire [31:0] G0, P0; 
    wire [31:0] G1, P1;
    wire [31:0] G2, P2;
    wire [31:0] G3, P3;
    wire [31:0] G4;
    wire [31:0] Carry;

    // Stage 0: Propagate & Generate
    assign P0 = input_a ^ input_b;
    assign G0 = input_a & input_b;

    // Stage 1 (distance = 1)
    assign G1[0] = G0[0];
    assign P1[0] = P0[0];
    genvar i1;
    generate
        for (i1 = 1; i1 < 32; i1 = i1 + 1) begin
            assign G1[i1] = G0[i1] | (P0[i1] & G0[i1-1]);
            assign P1[i1] = P0[i1] & P0[i1-1];
        end
    endgenerate

    // Stage 2 (distance = 2)
    assign G2[1:0] = G1[1:0];
    assign P2[1:0] = P1[1:0];
    genvar i2;
    generate
        for (i2 = 2; i2 < 32; i2 = i2 + 1) begin
            assign G2[i2] = G1[i2] | (P1[i2] & G1[i2-2]);
            assign P2[i2] = P1[i2] & P1[i2-2];
        end
    endgenerate

    // Stage 3 (distance = 4)
    assign G3[3:0] = G2[3:0];
    assign P3[3:0] = P2[3:0];
    genvar i3;
    generate
        for (i3 = 4; i3 < 32; i3 = i3 + 1) begin
            assign G3[i3] = G2[i3] | (P2[i3] & G2[i3-4]);
            assign P3[i3] = P2[i3] & P2[i3-4];
        end
    endgenerate

    // Stage 4 (distance = 8)
    assign G4[7:0] = G3[7:0];
    genvar i4;
    generate
        for (i4 = 8; i4 < 32; i4 = i4 + 1) begin
            assign G4[i4] = G3[i4] | (P3[i4] & G3[i4-8]);
        end
    endgenerate

    // Stage 5 (distance = 16)
    wire [31:0] G5;
    assign G5[15:0] = G4[15:0];
    genvar i5;
    generate
        for (i5 = 16; i5 < 32; i5 = i5 + 1) begin
            assign G5[i5] = G4[i5] | (P3[i5] & G4[i5-16]);
        end
    endgenerate

    // Final carry chain
    assign Carry[0] = carry_in;
    generate
        for (i1 = 1; i1 < 32; i1 = i1 + 1)
            assign Carry[i1] = G5[i1-1];
    endgenerate

    assign sum_out  = P0 ^ Carry;
    assign carry_out = G5[31];

endmodule