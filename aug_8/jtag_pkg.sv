`timescale 1ns/1ps
package jtag_pkg;
 
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  
  `include "jtag_trx.sv"
  `include "jtag_sequnce.sv"
  `include "jtag_sequncer.sv"
  `include "jtag_bfm.sv"
  `include "jtag_driver.sv"   
  `include "jtag_monitor.sv"
  `include "jtag_agent.sv"
  `include "jtag_scb.sv"
  `include "jtag_env.sv"  
 

endpackage
