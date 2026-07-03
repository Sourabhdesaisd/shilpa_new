// agent.sv

class debug_agent extends uvm_agent;

  `uvm_component_utils(debug_agent)

  // Sequencer handle
  debug_sequencer sqr;

  // Constructor
  function new(string name = "debug_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create sequencer
    sqr = debug_sequencer::type_id::create("sqr", this);
  endfunction

endclass
