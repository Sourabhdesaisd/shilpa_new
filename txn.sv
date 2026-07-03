
`include "uvm_macros.svh"
import uvm_pkg::*;
// tx.sv

/*class tx extends uvm_sequence_item;

// Register transaction with factory
`uvm_object_utils(tx)

// JTAG inputs
rand bit tms;
rand bit tdi;
rand bit trst_n;

// DUT output
bit tdo;

// Constructor
function new(string name = "tx");
  super.new(name);
endfunction

endclass */

class tx extends uvm_sequence_item;

  rand bit [6:0]  addr;
  rand bit [31:0] data;
  rand bit [1:0]  op;

  bit [40:0]      dmi_req;
  bit [40:0]      dmi_resp;

  `uvm_object_utils_begin(tx)
    `uvm_field_int(addr,    UVM_ALL_ON)
    `uvm_field_int(data,    UVM_ALL_ON)
    `uvm_field_int(op,      UVM_ALL_ON)
    `uvm_field_int(dmi_req, UVM_ALL_ON)
    `uvm_field_int(dmi_resp,UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "tx");
    super.new(name);
  endfunction

endclass
