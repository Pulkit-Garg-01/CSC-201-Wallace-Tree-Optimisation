`timescale 1ns / 1ps

// Testbench for 16-bit Wallace Tree Multiplier
module wallace_multiplier_16bit_tb;
  reg clock;
  reg reset;
  reg [15:0] operand_a, operand_b;
  wire [31:0] result_wallace;

  integer total_tests;
  integer passed_tests;
  integer failed_tests;

  // Wallace multiplier instance
  wallace_multiplier_16bit uut_wallace (
    .clk(clock),
    .rst(reset),
    .multiplicand(operand_a),
    .multiplier(operand_b),
    .result(result_wallace)
  );

  // Clock generator
  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  // Test task (Wallace only)
  task test_mult;
    input [15:0] val_a;
    input [15:0] val_b;
    reg [31:0] expected_result;
    reg [31:0] actual_result;
    begin
      total_tests = total_tests + 1;
      expected_result = val_a * val_b;
      
      @(posedge clock);
      operand_a <= val_a;
      operand_b <= val_b;
      
      repeat(6) @(posedge clock);
      actual_result = result_wallace;
      
      if (actual_result === expected_result) begin
        $display("PASS: %d x %d = %d", val_a, val_b, actual_result);
        passed_tests = passed_tests + 1;
      end else begin
        $display("FAIL: %d x %d = %d (expected %d)", val_a, val_b, actual_result, expected_result);
        failed_tests = failed_tests + 1;
      end
    end
  endtask

  // Main sequence
  initial begin
    total_tests = 0;
    passed_tests = 0;
    failed_tests = 0;
    reset = 1;
    operand_a = 0;
    operand_b = 0;

    #100;
    reset = 0;
    #100;

    // Tests
    test_mult(16'd0,     16'd0);
    test_mult(16'd1,     16'd1);
    test_mult(16'd2,     16'd3);
    test_mult(16'd5,     16'd7);
    test_mult(16'd12,    16'd15);
    test_mult(16'd16,    16'd32);
    test_mult(16'd128,   16'd256);
    test_mult(16'd1024,  16'd8);
    test_mult(16'hFFFF,  16'h0001);
    test_mult(16'h8000,  16'h0002);
    test_mult(16'h00FF,  16'h00FF);
    test_mult(16'd1234,  16'd5678);
    test_mult(16'd9999,  16'd1111);
    test_mult(16'd4321,  16'd1234);
    test_mult(16'd30000, 16'd200);
    test_mult(16'd50000, 16'd123);
    test_mult(16'hFFFF,  16'hFFFF);

    // Summary
    $display("\nTest Summary:");
    $display("Total:  %0d", total_tests);
    $display("Passed: %0d", passed_tests);
    $display("Failed: %0d", failed_tests);

    #100;
    $finish;
  end
endmodule
