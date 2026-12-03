onerror {quit -code 1}
if {![file isdirectory work]} {vlib work}
vlog -sv ../apb_slave.sv ../apb_regs_avalon.v tb_avalon.sv
vsim -voptargs=+acc work.tb_avalon
add wave -divider Avalon
add wave sim:/tb_avalon/clk sim:/tb_avalon/address sim:/tb_avalon/read sim:/tb_avalon/write sim:/tb_avalon/writedata sim:/tb_avalon/readdata sim:/tb_avalon/waitrequest
add wave -divider APB
add wave sim:/tb_avalon/dut/state sim:/tb_avalon/dut/psel sim:/tb_avalon/dut/penable sim:/tb_avalon/dut/pwrite sim:/tb_avalon/dut/paddr sim:/tb_avalon/dut/pwdata sim:/tb_avalon/dut/prdata sim:/tb_avalon/dut/pready
add wave -divider Registers
add wave sim:/tb_avalon/dut/lr2_slave/register_with_some_name sim:/tb_avalon/dut/lr2_slave/reg_date sim:/tb_avalon/dut/lr2_slave/reg_surname sim:/tb_avalon/dut/lr2_slave/reg_name
run 4 us
wave zoom full
