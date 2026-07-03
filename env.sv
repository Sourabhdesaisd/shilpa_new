// env.sv

class debug_env extends uvm_env;

  `uvm_component_utils(debug_env)

  // Agent handle
  debug_agent agent;

  // Constructor
  function new(string name = "debug_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create agent
    agent = debug_agent::type_id::create("agent", this);
  endfunction

endclass
