class jtag_driver extends uvm_driver #(jtag_txn);

`uvm_component_utils(jtag_driver)

// VIRTUAL INTERFACE//

virtual jtag_if vif;


 // BFM HANDLE//

jtag_bfm bfm;

function new(string name, uvm_component parent);
    super.new(name, parent);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);

   if (!uvm_config_db#(virtual jtag_if)::get(this, "", "vif", vif))
      `uvm_fatal("DRV", "VIF not found")

    bfm = new(vif);
endfunction


// RUN PHASE


task run_phase(uvm_phase phase);

    jtag_txn req;


    // START CLOCKS
    fork
      bfm.run_clock();
      bfm.run_dbg_clock();
      bfm.run_pclk();
    join_none

    // APPLY RESETS
bfm.apply_resets();

    // TAP RESEt
bfm.tap_reset();

 repeat(5)
 @(posedge vif.tclk);

  forever begin

      // GET SEQUENCE ITEM
seq_item_port.get_next_item(req);

      
      // DMI WRITE
 case(req.instr)

  // DMI ACCESS
  5'h11: begin


 case(req.op)

    2'b10: begin
      bfm.dmi_write(req.addr, req.data);
    end

    2'b01: begin
      bfm.dmi_read(req.addr, req.rdata);
    end
  
  endcase

end

  // IDCODE
  5'h01: begin
    bfm.read_idcode(req.rdata);
  end

  // BYPASS
  5'h1F: begin
    bfm.bypass_test();
  end

  default:
    `uvm_warning("DRV", $sformatf( "UNKNOWN TRANSACTION : INSTR=%0h OP=%0h",req.instr, req.op))
endcase
   

  
  
          // COMPLETE ITEM
seq_item_port.item_done();

    end

  endtask

endclass
