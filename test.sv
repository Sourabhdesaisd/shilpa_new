class debug_test extends uvm_test;

  `uvm_component_utils(debug_test)

  debug_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = debug_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

endclass

class dmi_write_test extends debug_test;

  `uvm_component_utils(dmi_write_test)

  dmi_write_seq seq;

  function new(string name = "dmi_write_test",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction


  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    seq = dmi_write_seq::type_id::create("seq");
  endfunction


  task run_phase(uvm_phase phase);

    phase.raise_objection(this);

    `uvm_info("DMI_WRITE_TEST",
              "Starting DMI Write Test",
              UVM_LOW)

    env.agent.sqr.start_clocks();

    env.agent.sqr.apply_resets();

    env.agent.sqr.tap_reset();

    seq.start(env.agent.sqr);

    `uvm_info("DMI_WRITE_TEST",
              "Completed DMI Write Test",
              UVM_LOW)

    phase.drop_objection(this);

  endtask

endclass
