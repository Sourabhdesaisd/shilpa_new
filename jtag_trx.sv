class jtag_txn extends uvm_sequence_item;
  
  randc bit [6:0]  addr;
  randc bit [31:0] data;
  rand bit [1:0]  op;  
  rand bit [4:0] instr;
  
       bit [31:0] rdata;

  constraint op_c {if (instr==5'h11)op inside{ 2'b00, 2'b01, 2'b10};
                   else
                   op==2'b00;}

  constraint instr_c{instr inside {5'h11, 5'h01,5'h1f};}
 
  // UVM Macros
    `uvm_object_utils_begin(jtag_txn)
    `uvm_field_int(addr,  UVM_ALL_ON)
    `uvm_field_int(data,  UVM_ALL_ON)
    `uvm_field_int(op,    UVM_ALL_ON)
    `uvm_field_int(rdata, UVM_ALL_ON)
    `uvm_field_int(instr,UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name="jtag_txn");
    super.new(name);
  endfunction

endclass
