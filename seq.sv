
class debug_base_seq extends uvm_sequence #(tx);

  `uvm_object_utils(debug_base_seq)

  function new(string name = "debug_base_seq");
    super.new(name);
  endfunction

  task pre_body();
    if(starting_phase != null)
      starting_phase.raise_objection(this);
  endtask

  task post_body();
    if(starting_phase != null)
      starting_phase.drop_objection(this);
  endtask

endclass

//DMI write_seq
class dmi_write_seq extends debug_base_seq;

  `uvm_object_utils(dmi_write_seq)
  `uvm_declare_p_sequencer(debug_sequencer)

  localparam bit [4:0] DMI_IR    = 5'h11;
  localparam bit [1:0] DMI_NOP   = 2'b00;
  localparam bit [1:0] DMI_READ  = 2'b01;
  localparam bit [1:0] DMI_WRITE = 2'b10;

  localparam bit [6:0]  DMCONTROL_ADDR = 7'h10;
  localparam bit [31:0] DMCONTROL_DATA  = 32'h0000_0001;

  bit [6:0]  exp_addr;
  bit [31:0] exp_data;
  bit [1:0]  exp_op;

  bit [40:0] dmi_req;
  bit [40:0] dmi_resp;

  bit [1:0]  resp_op;
  bit        pass_flag;
  int        timeout;

  // predicted outputs
  bit [1:0] exp_resp_op;
  bit       exp_hart_running;
  bit       exp_hart_halted;
  bit       exp_pb_insn_valid;

  function new(string name = "dmi_write_seq");
    super.new(name);
  endfunction

  // Predictor function 
  function void predict_expected_outputs(
    input  bit [31:0] data,
    output bit [1:0]  resp,
    output bit        hart_running,
    output bit        hart_halted,
    output bit        pb_insn_valid
  );

    resp         = DMI_NOP;
    pb_insn_valid = 1'b0;

    // For this testcase we write dmcontrol = 32'h0000_0001
    // dmactive=1, haltreq=0, resumereq=0, ndmreset=0
    if (data == 32'h0000_0001) begin
      hart_running = 1'b1;
      hart_halted  = 1'b0;
    end
    else if (data[31] == 1'b1) begin
      // haltreq
      hart_running = 1'b0;
      hart_halted  = 1'b1;
    end
    else if (data[30] == 1'b1) begin
      // resumereq
      hart_running = 1'b1;
      hart_halted  = 1'b0;
    end
    else begin
      hart_running = 1'b1;
      hart_halted  = 1'b0;
    end
  endfunction

  task body();

    pass_flag = 1'b1;
    timeout   = 20;

    // Stimulus
    exp_addr = DMCONTROL_ADDR;
    exp_data = DMCONTROL_DATA;
    exp_op   = DMI_WRITE;

    // Packet format used by  BFM: {addr, data, op}
    dmi_req = {exp_addr, exp_data, exp_op};

       // Self-prediction

    predict_expected_outputs(exp_data,
                             exp_resp_op,
                             exp_hart_running,
                             exp_hart_halted,
                             exp_pb_insn_valid);
    // Send DMI WRITE
       p_sequencer.jtag_ir_write(DMI_IR);
         p_sequencer.jtag_dr_41_transfer(dmi_req, dmi_resp);

    // Compare response opcode with prediction
        resp_op = dmi_resp[1:0];

    if (resp_op !== exp_resp_op) begin
      `uvm_error("DMI_WRITE",
        $sformatf("resp_op mismatch: exp=%0b act=%0b",
                  exp_resp_op, resp_op))
      pass_flag = 1'b0;
    end

    repeat (timeout) @(posedge p_sequencer.vif.PCLK);

    // Compare actual DUT outputs with predicted outputs
       
       if (p_sequencer.vif.hart_running !== exp_hart_running) begin
      `uvm_error("DMI_WRITE",
        $sformatf("hart_running mismatch: exp=%0b act=%0b",
                  exp_hart_running, p_sequencer.vif.hart_running))
      pass_flag = 1'b0;
    end

    if (p_sequencer.vif.hart_halted !== exp_hart_halted) begin
      `uvm_error("DMI_WRITE",
        $sformatf("hart_halted mismatch: exp=%0b act=%0b",
                  exp_hart_halted, p_sequencer.vif.hart_halted))
      pass_flag = 1'b0;
    end

    if (p_sequencer.vif.pb_insn_valid !== exp_pb_insn_valid) begin
      `uvm_error("DMI_WRITE",
        $sformatf("pb_insn_valid mismatch: exp=%0b act=%0b",
                  exp_pb_insn_valid, p_sequencer.vif.pb_insn_valid))
      pass_flag = 1'b0;
    end

 
    // Final result
    
    if (pass_flag) begin
      `uvm_info("DMI_WRITE",
        $sformatf("PASS: addr=%0h data=%0h op=%0b resp_op=%0b",
                  exp_addr, exp_data, exp_op, resp_op),
        UVM_LOW)
    end

  endtask

endclass
