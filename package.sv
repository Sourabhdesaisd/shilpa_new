//`timescale 1ns/1ps `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/seqr.sv"


/* package debug_pkg;

  `include "uvm_macros.svh"
  import uvm_pkg::*;

  `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/jtag_bfm.sv"
  `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/txn.sv"
  `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/seqr.sv"
  `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/agent.sv"
  `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/env.sv"
  `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/seq.sv"
  `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/test.sv"

endpackage*/

package debug_pkg;

  `include "uvm_macros.svh"
  import uvm_pkg::*;

`include "/home/vv2trainee9/Desktop/Debug/UVM/TB/txn.sv"
//`include "/home/vv2trainee9/Desktop/Debug/UVM/TB/jtag_bfm.sv"
`include "/home/vv2trainee9/Desktop/Debug/UVM/TB/jtag_bfm.sv"
`include "/home/vv2trainee9/Desktop/Debug/UVM/TB/seqr.sv"
`include "/home/vv2trainee9/Desktop/Debug/UVM/TB/seq.sv"

`include "/home/vv2trainee9/Desktop/Debug/UVM/TB/agent.sv"
`include "/home/vv2trainee9/Desktop/Debug/UVM/TB/env.sv"
 `include "/home/vv2trainee9/Desktop/Debug/UVM/TB/test.sv"
endpackage
