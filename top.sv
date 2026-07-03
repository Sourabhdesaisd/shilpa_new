//`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

`include "package.sv"
 import debug_pkg::*;

//`include "intf.sv"

module tb_top;

debug_if intf();

debug_module dut(
  .tck(intf.tck),
  .tms(intf.tms),
  .tdi(intf.tdi),
  .trst_n(intf.trst_n),
  .tdo(intf.tdo),
  .dbg_clk(intf.dbg_clk),
  .dbg_resetn(intf.dbg_resetn),
  .PCLK(intf.PCLK),
  .PRESETn(intf.PRESETn),
  .pb_insn_valid(intf.pb_insn_valid),
  .pb_insn(intf.pb_insn),
  .hart_running(intf.hart_running),
  .hart_halted(intf.hart_halted),
  .hart_reset(intf.hart_reset)
);
initial begin
  uvm_config_db#(virtual debug_if)::set(null, "*", "vif", intf);
  uvm_factory::get().print();
  run_test("");
end
  initial begin
    $shm_open("wave.shm");
    $shm_probe("ACTMF");
  end
endmodule
