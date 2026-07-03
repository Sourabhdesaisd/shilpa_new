// seqr.sv

/*class debug_sequencer extends uvm_sequencer #(tx);

  `uvm_component_utils(debug_sequencer)

  virtual debug_if vif;
  jtag_bfm bfm;

  function new(string name = "debug_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual debug_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Unable to get vif")

    bfm = new(vif);
  endfunction

  task jtag_ir_write(bit [4:0] ir);
    bit [4:0] ir_resp;
    bfm.shift_ir(ir, ir_resp);
  endtask

  task jtag_dr_read(int width, output bit [31:0] data);
    bit [31:0] dout32;
    bit [40:0] dout41;

    if (width == 32) begin
      bfm.shift_dr(32'h0, dout32);
      data = dout32;
    end
    else if (width == 41) begin
      bfm.shift_dr_41(41'h0, dout41);
      data = dout41[31:0];
    end
    else begin
      data = '0;
      `uvm_error("SEQR", $sformatf("Unsupported DR width %0d", width))
    end
  endtask

  task jtag_dr_41_transfer(bit [40:0] din, output bit [40:0] dout);
    bfm.shift_dr_41(din, dout);
  endtask

  task tap_reset();
    bfm.tap_reset();
  endtask

  task apply_resets();
    bfm.apply_resets();
  endtask

  task start_clocks();
    fork
      bfm.run_clock();
      bfm.run_dbg_clock();
      bfm.run_pclk();
    join_none
  endtask

endclass*/

// seqr.sv

class debug_sequencer extends uvm_sequencer #(tx);

  `uvm_component_utils(debug_sequencer)

  virtual debug_if vif;
  jtag_bfm bfm;

  function new(string name = "debug_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual debug_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Unable to get vif")

    bfm = new(vif);
  endfunction

  task jtag_ir_write(bit [4:0] ir);
    bit [4:0] ir_resp;
    bfm.goto_shift_ir();
    bfm.shift_ir(ir, ir_resp);
  endtask

  task jtag_dr_read(int width, output bit [31:0] data);
    bit [31:0] dout32;
    bit [40:0] dout41;

    bfm.goto_shift_dr();

    if (width == 32) begin
      bfm.shift_dr(32'h0, dout32);
      data = dout32;
    end
    else if (width == 41) begin
      bfm.shift_dr_41(41'h0, dout41);
      data = dout41[31:0];
    end
    else begin
      data = '0;
      `uvm_error("SEQR", $sformatf("Unsupported DR width %0d", width))
    end
  endtask

  task jtag_dr_41_transfer(bit [40:0] din, output bit [40:0] dout);
    bfm.goto_shift_dr();
    bfm.shift_dr_41(din, dout);
  endtask

  task tap_reset();
    bfm.tap_reset();
  endtask

  task apply_resets();
    bfm.apply_resets();
  endtask

  task start_clocks();
    fork
      bfm.run_clock();
      bfm.run_dbg_clock();
      bfm.run_pclk();
    join_none
  endtask

endclass
