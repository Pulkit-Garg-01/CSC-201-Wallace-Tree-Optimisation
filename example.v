`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2025 19:46:06
// Design Name: 
// Module Name: example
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


// Partial Full Adder: Computes sum and generates propagate/generate signals
module partial_full_adder (
    input  wire in_a,
    input  wire in_b,
    input  wire carry_in,
    output wire sum_out,
    output wire propagate,
    output wire generate_out
);
    assign sum_out = in_a ^ in_b ^ carry_in;
    assign propagate = in_a ^ in_b;
    assign generate_out = in_a & in_b;
endmodule
