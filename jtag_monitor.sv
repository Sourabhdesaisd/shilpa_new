
class jtag_monitor extends uvm_monitor;

  `uvm_component_utils(jtag_monitor)

 
  virtual jtag_if vif;

  
  // ANALYSIS PORT
  
  uvm_analysis_port #(jtag_txn) mon_ap;

  
  function new(string name, uvm_component parent);

    super.new(name, parent);

    mon_ap = new("mon_ap", this);

  endfunction


  
  // BUILD PHASE
 
  function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    if(!uvm_config_db#(virtual jtag_if)::get(
          this, "", "vif", vif))
    begin
      `uvm_fatal("MON", "VIRTUAL INTERFACE NOT FOUND")
    end

  endfunction


  
  // RUN PHASE
 
  task run_phase(uvm_phase phase);

    jtag_txn txn;

    forever begin

      txn = jtag_txn::type_id::create("txn");

            @(posedge vif.tclk);

           txn.instr = 5'h11;

     
      if(vif.tms == 0 && vif.tdi == 1) begin

        txn.op = 2'b10;

// `uvm_info("MON","DMI WRITE DETECTED", UVM_LOW)

      end

      
      // DMI READ DETECT
      
      else if(vif.tms == 0 && vif.tdi == 0) begin

        txn.op = 2'b01;

// `uvm_info("MON", "DMI READ DETECTED", UVM_LOW)

      end

      
      // SEND TO SCOREBOARD
      
      mon_ap.write(txn);

    end

  endtask

endclass
