`timescale 1ns / 1ps

// Testbench for 16-bit Array Multiplier only
module array_mult_tb;
  reg clock;
  reg reset;
  reg [15:0] operand_a, operand_b;
  wire [31:0] result_array;

  integer total_tests;
  integer passed_tests;
  integer failed_tests;

  // Instantiate Array Multiplier (combinational)
  array_multiplier_cla uut_array (
    .a(operand_a),
    .b(operand_b),
    .product(result_array)
  );

  // Clock generation: 10ns period
  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  // Test task (ARRAY only)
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
      
      #10; // allow combinational logic to settle
      actual_result = result_array;

      if (actual_result === expected_result) begin
        $display("PASS: %d x %d = %d", val_a, val_b, actual_result);
        passed_tests = passed_tests + 1;
      end else begin
        $display("FAIL: %d x %d = %d (expected %d)", val_a, val_b, actual_result, expected_result);
        failed_tests = failed_tests + 1;
      end
    end
  endtask

  // Main test sequence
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

    // =======================
    //  ARRAY TESTCASES
    // =======================

    // Basic sanity
    $display("\n[Basic sanity] 0 x 0 (ARRAY)");
    test_mult(16'd0, 16'd0);

    $display("[Basic sanity] 1 x 1 (ARRAY)");
    test_mult(16'd1, 16'd1);

    $display("[Basic sanity] 2 x 3 (ARRAY)");
    test_mult(16'd2, 16'd3);

    // Small numbers
    $display("\n[Small numbers] 5 x 7 (ARRAY)");
    test_mult(16'd5, 16'd7);

    $display("[Small numbers] 12 x 15 (ARRAY)");
    test_mult(16'd12, 16'd15);

    // Powers of 2
    $display("\n[Powers of 2] 16 x 32 (ARRAY)");
    test_mult(16'd16, 16'd32);

    $display("[Powers of 2] 128 x 256 (ARRAY)");
    test_mult(16'd128, 16'd256);

    $display("[Powers of 2] 1024 x 8 (ARRAY)");
    test_mult(16'd1024, 16'd8);

    // Boundary patterns
    $display("\n[Boundary patterns] FFFF x 0001 (ARRAY)");
    test_mult(16'hFFFF, 16'h0001);

    $display("[Boundary patterns] 8000 x 0002 (ARRAY)");
    test_mult(16'h8000, 16'h0002);

    $display("[Boundary patterns] 00FF x 00FF (ARRAY)");
    test_mult(16'h00FF, 16'h00FF);

    // Spread random-like values
    $display("\n[Spread random-like] 1234 x 5678 (ARRAY)");
    test_mult(16'd1234, 16'd5678);

    $display("[Spread random-like] 9999 x 1111 (ARRAY)");
    test_mult(16'd9999, 16'd1111);

    $display("[Spread random-like] 4321 x 1234 (ARRAY)");
    test_mult(16'd4321, 16'd1234);

    // Large mixed ranges
    $display("\n[Large mixed] 30000 x 200 (ARRAY)");
    test_mult(16'd30000, 16'd200);

    $display("[Large mixed] 50000 x 123 (ARRAY)");
    test_mult(16'd50000, 16'd123);

    // Maximum limit
    $display("\n[Maximum limit] FFFF x FFFF (ARRAY)");
    test_mult(16'hFFFF, 16'hFFFF);

    // Summary
    $display("\nTest Summary:");
    $display("Total:  %0d", total_tests);
    $display("Passed: %0d", passed_tests);
    $display("Failed: %0d", failed_tests);

    if (failed_tests == 0)
      $display("ALL TESTS PASSED!");
    else
      $display("SOME TESTS FAILED!");

    #100;
    $finish;
  end
endmodule
