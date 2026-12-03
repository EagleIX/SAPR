`timescale 1ns/1ps
module tb_avalon;
  reg clk = 0, reset_n = 0;
  reg [1:0] address = 0;
  reg read = 0, write = 0;
  reg [31:0] writedata = 0;
  wire [31:0] readdata;
  wire waitrequest;
  int errors = 0;

  apb_regs_avalon dut (
    .clk(clk), .reset_n(reset_n), .avs_s0_address(address),
    .avs_s0_read(read), .avs_s0_write(write), .avs_s0_writedata(writedata),
    .avs_s0_readdata(readdata), .avs_s0_waitrequest(waitrequest)
  );

  always #10 clk = ~clk;

  // Accesses start on the falling edge and finish on an Avalon clock edge.
  task await_transfer;
    int cycles;
    cycles = 0;
    do begin
      @(posedge clk);
      cycles++;
      if (cycles > 10) $fatal(1, "Avalon timeout");
    end while (waitrequest);
    if (cycles < 2) $fatal(1, "Avalon request completed before APB");
  endtask

  task av_write(input [1:0] reg_num, input [31:0] value);
    @(negedge clk);
    address = reg_num;
    writedata = value;
    write = 1;
    await_transfer();
    @(negedge clk);
    write = 0;
  endtask

  task check(input [1:0] reg_num, input [31:0] expected);
    @(negedge clk);
    address = reg_num;
    read = 1;
    await_transfer();
    if (readdata === expected)
      $display("OK offset 0x%02h = %08h", {4'b0, reg_num, 2'b00}, readdata);
    else begin
      $display("ERROR reg %0d = %08h, expected %08h", reg_num, readdata, expected);
      errors++;
    end
    @(negedge clk);
    read = 0;
  endtask

  initial begin
    repeat (3) @(negedge clk);
    reset_n = 1;
    check(0, 0); check(1, 0); check(2, 0); check(3, 0);

    av_write(0, 32'h1234_5678); check(0, 32'hAAAA_AAAA);
    av_write(0, 32'h1);         check(0, 32'h5555_5555);

    // Keep write asserted and change the address immediately after completion.
    @(negedge clk);
    write = 1; address = 0; writedata = 15; await_transfer();
    @(negedge clk);
    address = 1; writedata = 32'h1811_2026; await_transfer();
    @(negedge clk);
    address = 2; writedata = 32'h4F72_6C6F; await_transfer();
    @(negedge clk);
    address = 3; writedata = 32'h446D_6974; await_transfer();
    @(negedge clk);
    write = 0;
    check(0, 32'h5555_5555);
    check(1, 32'h1811_2026);
    check(2, 32'h4F72_6C6F);
    check(3, 32'h446D_6974);

    if (errors == 0)
      $display("TEST PASSED");
    else
      $fatal(1, "TEST FAILED, errors: %0d", errors);
  end
endmodule
