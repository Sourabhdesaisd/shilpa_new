

`ifndef JTAG_BOOT_SEQUENCE_SV
`define JTAG_BOOT_SEQUENCE_SV



class boot_base_seq extends uvm_sequence #(jtag_txn);

  `uvm_object_utils(boot_base_seq)

  function new(string name="boot_base_seq");
    super.new(name);
  endfunction

endclass



//--------------------CPU HALT--------------------------

//------------------CPU HALT SELF CHECKING------------------

class haltreq_seq extends boot_base_seq;

  `uvm_object_utils(haltreq_seq)

  function new(string name="haltreq_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

//    bit [31:0] expected_dmstatus;
//    bit [31:0] actual_dmstatus;

//    expected_dmstatus = 32'h0000_0302;

    req = jtag_txn::type_id::create("req");

    //------------------------------------------------------
    // Write DMCONTROL (HALTREQ)
    //------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;               // Write
      req.addr  = 7'h10;               // DMCONTROL
      req.data  = 32'h8000_0001;       // HALTREQ + DMACTIVE

    finish_item(req);

    `uvm_info(get_type_name(),
      $sformatf("WRITE DMCONTROL : DATA = %08h", req.data),
      UVM_LOW)

    //------------------------------------------------------
    // Read DMSTATUS
    //------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b01;               // Read
      req.addr  = 7'h11;               // DMSTATUS

    finish_item(req);

    //------------------------------------------------------
    // Driver should update req.rdata
    //------------------------------------------------------
//    actual_dmstatus = req.rdata;

    //------------------------------------------------------
    // Self Check
    //------------------------------------------------------
	/*
    if (actual_dmstatus == expected_dmstatus) begin
      `uvm_info(get_type_name(),
        $sformatf("PASS : DMSTATUS Expected = %08h Actual = %08h",
                  expected_dmstatus,
                  actual_dmstatus),
        UVM_LOW)
    end
    else begin
      `uvm_error(get_type_name(),
        $sformatf("FAIL : DMSTATUS Expected = %08h Actual = %08h",
                  expected_dmstatus,
                  actual_dmstatus))
    end
	*/
  endtask

endclass




//--------------------CPU RESUME--------------------------

//------------------CPU RESUME SELF CHECKING------------------

class resumereq_seq extends boot_base_seq;

  `uvm_object_utils(resumereq_seq)

  function new(string name="resumereq_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

//    bit [31:0] expected_dmstatus;
//    bit [31:0] actual_dmstatus;

//    expected_dmstatus = 32'h0000_0C02;

    req = jtag_txn::type_id::create("req");

    //------------------------------------------------------
    // Write DMCONTROL (RESUMEREQ)
    //------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;               // Write
      req.addr  = 7'h10;               // DMCONTROL
      req.data  = 32'h4000_0001;       // RESUMEREQ + DMACTIVE

    finish_item(req);

    `uvm_info(get_type_name(),
      $sformatf("WRITE DMCONTROL : DATA = %08h", req.data),
      UVM_LOW)

    //------------------------------------------------------
    // Read DMSTATUS
    //------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b01;               // Read
      req.addr  = 7'h11;               // DMSTATUS

    finish_item(req);

    //------------------------------------------------------
    // Driver should update req.rdata
    //------------------------------------------------------
//    actual_dmstatus = req.rdata;

    //------------------------------------------------------
    // Self Check
    //------------------------------------------------------
	/*
    if (actual_dmstatus == expected_dmstatus) begin
      `uvm_info(get_type_name(),
        $sformatf("PASS : DMSTATUS Expected = %08h Actual = %08h",
                  expected_dmstatus,
                  actual_dmstatus),
        UVM_LOW)
    end
    else begin
      `uvm_error(get_type_name(),
        $sformatf("FAIL : DMSTATUS Expected = %08h Actual = %08h",
                  expected_dmstatus,
                  actual_dmstatus))
    end
	*/
  endtask

endclass



//--------------------NDM RESET--------------------------

class ndmreset_seq extends boot_base_seq;

  `uvm_object_utils(ndmreset_seq)

  function new(string name="ndmreset_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("req");

    //------------------------------------------------------
    // Write DMCONTROL (ndmreset)
    //------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;               // Write
      req.addr  = 7'h10;               // DMCONTROL
      req.data  = 32'h0000_0003;       // ndmreset + DMACTIVE

    finish_item(req);

  endtask

endclass







//---------------------IMEM SINGLE WRITE----------------------
class imem_single_write_seq extends boot_base_seq;

  `uvm_object_utils(imem_single_write_seq)

  function new(string name="imem_single_write_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

   // string  hex_file;
    integer fd;
    integer status;

    bit [31:0] instruction;
    int unsigned imem_addr;

    string hex_file;

if (!$value$plusargs("HEX_FILE=%s", hex_file))
begin
    `uvm_fatal("BOOT_SEQ","HEX_FILE plusarg not specified")
end

`uvm_info("BOOT_SEQ",$sformatf("Loading HEX File : %s", hex_file),
          UVM_LOW)    


    fd = $fopen(hex_file,"r");

    if(fd == 0)
      `uvm_fatal("BOOT_SEQ",$sformatf("Cannot open %s",hex_file));

    
    // Configure SBCS
    

    req = jtag_txn::type_id::create("sbcs");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h38;          // SBCS
      req.data  = 32'h00020000;   // 32-bit Access

    finish_item(req);

    
    // Start Programming IMEM
    

    imem_addr = 32'h00000000;

   while (1) begin

    status = $fscanf(fd, "%h", instruction);

    if (status != 1)
        break;

    // Program IMEM
 
      // Write SBADDRESS0
      

      req = jtag_txn::type_id::create("sbaddr");

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h39;      // SBADDRESS0
        req.data  = imem_addr;

      finish_item(req);

      
      // Write SBDATA0
      

      req = jtag_txn::type_id::create("sbdata");

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h3C;      // SBDATA0
        req.data  = instruction;

      finish_item(req);

      `uvm_info("BOOT_SEQ",
        $sformatf("IMEM[%08h] <= %08h",imem_addr,instruction),
        UVM_MEDIUM)

      imem_addr += 4;

    end

    $fclose(fd);

    `uvm_info("BOOT_SEQ", "Instruction loading completed.",UVM_LOW);

// Trigger Boot Load Complete Event


//uvm_event_pool::get_global("BOOT_LOAD_DONE").trigger();
endtask

endclass









// IMEM READ


class imem_read_seq extends boot_base_seq;

  `uvm_object_utils(imem_read_seq)

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("imem_rd");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b01;

      //  IMEM READ REGISTER
      req.addr  = 7'h3C;

    finish_item(req);

  endtask

endclass





// IMEM WRITE READBACK


class imem_write_readback_seq extends boot_base_seq;

  `uvm_object_utils(imem_write_readback_seq)

  task body();

    jtag_txn req;

    bit [31:0] image[$] = '{
      32'h00500093,
      32'h00A00113,
      32'h002081B3
    };

    foreach(image[i]) begin

      req = jtag_txn::type_id::create($sformatf("wr_%0d",i));

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h3C;
        req.data  = image[i];

      finish_item(req);

    end

    foreach(image[i]) begin

      req = jtag_txn::type_id::create($sformatf("rd_%0d",i));

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b01;
        req.addr  = 7'h3C;

      finish_item(req);

    end

  endtask

endclass





// DMEM READ


class dmem_read_seq extends boot_base_seq;

  `uvm_object_utils(dmem_read_seq)

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("dmem_rd");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b01;

      req.addr  = 7'h21;

    finish_item(req);

  endtask

endclass



// DMEM WRITE READBACK

class dmem_write_readback_seq extends boot_base_seq;

  `uvm_object_utils(dmem_write_readback_seq)

  task body();

    jtag_txn req;

    bit [31:0] data_img[$] = '{
      32'h15398648,
      32'h12128303,
      32'hA2C89211
    };

    foreach(data_img[i]) begin

      req = jtag_txn::type_id::create($sformatf("wr_%0d",i));

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h21;
        req.data  = data_img[i];

      finish_item(req);

    end

    foreach(data_img[i]) begin

      req = jtag_txn::type_id::create($sformatf("rd_%0d",i));

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b01;
        req.addr  = 7'h21;

      finish_item(req);

    end

  endtask

endclass



// PROGRAM PC ZERO


class program_pc_zero_seq extends boot_base_seq;

  `uvm_object_utils(program_pc_zero_seq)

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("pc_zero");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      // TODO : PC REGISTER
      req.addr  = 7'h22;

      req.data  = 32'h0000_0000;

    finish_item(req);

  endtask

endclass



// PROGRAM CUSTOM PC


class program_pc_custom_seq extends boot_base_seq;

  `uvm_object_utils(program_pc_custom_seq)

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("pc_custom");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h22;//TODO
      req.data  = 32'h0000_0100;

    finish_item(req);

  endtask

endclass






// FULL BOOT FLOW

class boot_flow_seq extends boot_base_seq;

  `uvm_object_utils(boot_flow_seq)

  task body();

    imem_single_write_seq imem_seq;

    imem_seq = imem_single_write_seq::type_id::create("imem_seq");

    imem_seq.start(m_sequencer);
 
// Trigger Boot Load Complete Event

uvm_event_pool::get_global("BOOT_LOAD_DONE").trigger();
  
  endtask

endclass







//---------------------ALL PB INSN EXE SEQ-------------------------
class progbuf_insn_execute_seq extends boot_base_seq;

  `uvm_object_utils(progbuf_insn_execute_seq)

  jtag_txn req;

  function new(string name="progbuf_insn_execute_seq");
    super.new(name);
  endfunction

  task body();

    req = jtag_txn::type_id::create("PB_EXE");


    //------------------------------------------------------
    // STEP-1 : Load Program Buffer
    //------------------------------------------------------
	
	assert(req.randomize());
    for(int i=0;i<16;i++) begin

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h20 + i;
        req.data = req.pb_instr[i];

      finish_item(req);

      `uvm_info(get_type_name(),
                $sformatf("Loaded PB[%0d] Addr=0x%0h Data=0x%08h",
                          i, req.addr, req.data),
                UVM_LOW)

    end

    //------------------------------------------------------
    // STEP-2 : Execute Program Buffer
    //------------------------------------------------------

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h17;              // COMMAND
      req.data  = 32'h00040000;       // Example Execute Command

    finish_item(req);

    //------------------------------------------------------
    // Wait for Completion
    //------------------------------------------------------
 

  endtask

endclass





//---------------------EBREAK INSN EXE SEQ-------------------------
class ebreak_insn_execute_seq extends boot_base_seq;

  `uvm_object_utils(ebreak_insn_execute_seq)

  jtag_txn req;

  // Program Buffer Instructions
  bit [31:0] pb_instr[16];

  function new(string name="ebreak_insn_execute_seq");
    super.new(name);
  endfunction

  task body();

    req = jtag_txn::type_id::create("PB_EXE");

    //------------------------------------------------------
    // Initialize Program Buffer Instructions
    //------------------------------------------------------

    pb_instr[0]   = 32'h00A00293;   // addi x5,x0,10
	pb_instr[1]   = 32'h01400313;   // addi x6,x0,20
	pb_instr[2]   = 32'h006283B3;   // add x7,x5,x6
	pb_instr[3]   = 32'h40530433;   // sub x8,x6,x5
    pb_instr[4]   = 32'h0062F4B3;   // and x9,x5,x6
	pb_instr[5]   = 32'h0062E533;   // or x10,x5,x6
	pb_instr[6]   = 32'h0062C5B3;   // xor x11,x5,x6
	pb_instr[7]   = 32'h00129293;   // slli x5,x5,1
	pb_instr[8]   = 32'h00135313;   // srli x6,x6,1
	pb_instr[9]   = 32'h00538613;   // addi x12,x7,5
	pb_instr[10]  = 32'h008606B3;   // add x13,x12,x8
	pb_instr[11]  = 32'hFFB68713;   // addi x14,x13,-5
	pb_instr[12]  = 32'h00070793;   // addi x15,x14,0
	pb_instr[13]  = 32'h00178813;   // addi x16,x15,1
	pb_instr[14]  = 32'h010808B3;   // add x17,x16,x16
	pb_instr[15]  = 32'h01188933;   // add x18,x17,x17
	
   

    //------------------------------------------------------
    // STEP-1 : Load Program Buffer
    //------------------------------------------------------

    for(int i=0;i<16;i++) begin

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h20 + i;
        req.data  = pb_instr[i];

      finish_item(req);

      `uvm_info(get_type_name(),
                $sformatf("Loaded PB[%0d] Addr=0x%0h Data=0x%08h",
                          i, req.addr, req.data),
                UVM_LOW)

    end

    //------------------------------------------------------
    // STEP-2 : Execute Program Buffer
    //------------------------------------------------------

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h17;              // COMMAND
      req.data  = 32'h00040000;       // Example Execute Command

    finish_item(req);

    //------------------------------------------------------
    // Wait for Completion
    //------------------------------------------------------
 

  endtask

endclass





//---------------------B2B COMMAND------------------------
class progbuf_insn_execute2_seq extends boot_base_seq;

  `uvm_object_utils(progbuf_insn_execute2_seq)

  jtag_txn req;

  function new(string name="progbuf_insn_execute2_seq");
    super.new(name);
  endfunction

  task body();

    req = jtag_txn::type_id::create("PB_EXE");


    //------------------------------------------------------
    // STEP-1 : Load Program Buffer
    //------------------------------------------------------
	
	assert(req.randomize());
    for(int i=0;i<16;i++) begin

      start_item(req);

        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h20 + i;
        req.data = req.pb_instr[i];

      finish_item(req);

      `uvm_info(get_type_name(),
                $sformatf("Loaded PB[%0d] Addr=0x%0h Data=0x%08h",
                          i, req.addr, req.data),
                UVM_LOW)

    end

    //------------------------------------------------------
    // STEP-2 : Execute Program Buffer
    //------------------------------------------------------

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h17;              // COMMAND
      req.data  = 32'h00040000;       // Example Execute Command

    finish_item(req);

	//------------------------------------------------------
    // STEP-3 : sending again commad
    //------------------------------------------------------

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h17;              // COMMAND
      req.data  = 32'h00040012;       // Example Execute Command

    finish_item(req);


    //------------------------------------------------------
    // Wait for Completion
    //------------------------------------------------------
 

  endtask

endclass






//------------------------------CSR WRITE SEQ-------------------------------
class csr_write_seq extends boot_base_seq;

  `uvm_object_utils(csr_write_seq)

  function new(string name="csr_write_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    bit [15:0] csr_addr[$] = '{
      16'h300, // mstatus//
      16'h304, // mie//
      16'h344, // mip//
      16'h340, // mscratch//
      16'h305, // mtvec//****
      16'h341, // mepc//
      16'h342, // mcause//
      16'h343, // mtval//
      16'h180 // satp//
//      16'h7B0, // dcsr
//      16'h7B1  // dpc
    };

     bit [31:0] wr_data[$] = '{           
      32'h0000BEEF,
      32'h0000BEEF,
      32'hDEADBEEF,
      32'h1234BEEF,
      32'h0000BEEF,
      32'hABCDBEEF,
      32'h9753FFFF,
      32'h1111BEEF,
      32'h1234BEEF
//      32'h00000000,
//      32'h80001000
    };

    foreach(csr_addr[i]) begin

      // Write DATA0
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h04;
        req.data  = wr_data[i];
      finish_item(req);

      // Write COMMAND Register (Access Register Write)
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h17;
        req.data  = {8'h00,4'h0,1'b0,1'b0,1'b1,1'b1,csr_addr[i]};
      finish_item(req);

      `uvm_info(get_type_name(),
        $sformatf("CSR Address = 0x%0h Write Completed", csr_addr[i]),
        UVM_LOW)

    end
/*
      // Write DATA0
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h04;
        req.data  = 32'h1234_9876;
      finish_item(req);

      // Write COMMAND Register (Access Register Write)
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h17;
        req.data  = 32'h0003_0341;
      finish_item(req);
*/

  endtask

endclass




//-------------------------------CSR READ SEQ--------------------------------
class csr_read_seq extends boot_base_seq;

  `uvm_object_utils(csr_read_seq)

  function new(string name = "csr_read_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;


    // CSR Addresses
    bit [15:0] csr_addr[$] = '{
      16'h301, // misa
      16'hF14, // mhartid//***
      16'hF11, // mvendorid//
      16'hF12, // marchid//
      16'hF13, // mimpid//
      16'h300, // mstatus//
      16'h304, // mie//
      16'h344, // mip//
      16'h340, // mscratch//
      16'h305, // mtvec//****
      16'h341, // mepc//
      16'h342, // mcause//
      16'h343, // mtval//
      16'h180 // satp//
//      16'h7B0, // dcsr
//      16'h7B1  // dpc
    };

    foreach(csr_addr[i]) begin

      // Write COMMAND register (Access Register Read)
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h17;
        req.data  = {8'h00,4'h0,1'b0,1'b0,1'b1,1'b0,csr_addr[i]};
      finish_item(req);

      // Read DATA0
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b01;
        req.addr  = 7'h04;
      finish_item(req);

      `uvm_info(get_type_name(),
        $sformatf("CSR Address = 0x%0h Read Completed", csr_addr[i]),
        UVM_LOW)

    end

  endtask

endclass






//-------------------------------GPR READ SEQ--------------------------------
class gpr_read_seq extends boot_base_seq;

  `uvm_object_utils(gpr_read_seq)

  function new(string name = "gpr_read_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;


	  req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h04;
		req.data  = 32'h12345678;
      finish_item(req);


      // Write COMMAND register (Access Register Read)
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b10;
        req.addr  = 7'h17;
        req.data  = 32'h00021001;
      finish_item(req);

      // Read DATA0
      req = jtag_txn::type_id::create("req");
      start_item(req);
        req.instr = 5'h11;
        req.op    = 2'b01;
        req.addr  = 7'h04;
      finish_item(req);

//      `uvm_info(get_type_name(),
//	  		  $sformatf("CSR Address = 0x%0h Read Completed", 4'h0F),
//        UVM_LOW)


  endtask

endclass



















//===================================================================================

//-------------------------------------halt_and_run_seq--------------------------------------------
class halt_and_run_seq extends boot_base_seq;

  `uvm_object_utils(halt_and_run_seq)

  function new(string name = "halt_and_run_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
	resumereq_seq resemu_seq;

	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
//	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);


    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

  endtask

endclass






//-------------------------------------programbuf_insn_execute_seq--------------------------------------------
class pbinsn_execute_seq extends boot_base_seq;

  `uvm_object_utils(pbinsn_execute_seq)

  function new(string name = "pbinsn_execute_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
	progbuf_insn_execute_seq pb_seq;
	resumereq_seq resemu_seq;

	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
//	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    pb_seq = progbuf_insn_execute_seq::type_id::create("pb_seq");
    pb_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

  endtask

endclass





//-------------------------------------programbuf_ebreak_insn_execute_seq--------------------------------------------
class pb_ebreakinsn_execute_seq extends boot_base_seq;

  `uvm_object_utils(pb_ebreakinsn_execute_seq)

  function new(string name = "pb_ebreakinsn_execute_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
	ebreak_insn_execute_seq pb_seq;
	resumereq_seq resemu_seq;

	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
//	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    pb_seq = ebreak_insn_execute_seq::type_id::create("progbuf_insn_execute_seq");
    pb_seq.start(m_sequencer);
    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

  endtask

endclass



//-------------------------------------sending b2b command seq--------------------------------------------
class command_busy_seq extends boot_base_seq;

  `uvm_object_utils(command_busy_seq)

  function new(string name = "command_busy_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
	progbuf_insn_execute2_seq pb_seq;
	resumereq_seq resemu_seq;

	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
//	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    pb_seq = progbuf_insn_execute2_seq::type_id::create("progbuf_insn_execute2_seq");
    pb_seq.start(m_sequencer);
	
    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

  endtask

endclass



//-------------------------------------abstract_csr_write_seq------------------------------------------
class csr_reg_write_seq extends boot_base_seq;

  `uvm_object_utils(csr_reg_write_seq)

  function new(string name = "csr_reg_write_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
	csr_write_seq csr_w_seq;
	resumereq_seq resemu_seq;

	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
//	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    csr_w_seq = csr_write_seq::type_id::create("csr_w_seq");
    csr_w_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

  endtask

endclass






//-------------------------------------abstract_csr_read_seq------------------------------------------
class csr_reg_read_seq extends boot_base_seq;

  `uvm_object_utils(csr_reg_read_seq)

  function new(string name = "csr_reg_read_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
	csr_read_seq csr_r_seq;
	resumereq_seq resemu_seq;

	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
//	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    csr_r_seq = csr_read_seq::type_id::create("csr_r_seq");
    csr_r_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

  endtask

endclass





//-------------------------------------abstract_gpr_read_seq------------------------------------------
class gpr_reg_read_seq extends boot_base_seq;

  `uvm_object_utils(gpr_reg_read_seq)

  function new(string name = "gpr_reg_read_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
	gpr_read_seq gsr_r_seq;
	resumereq_seq resemu_seq;

	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
//	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    gsr_r_seq = gpr_read_seq::type_id::create("gsr_r_seq");
    gsr_r_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

  endtask

endclass

















//------------------------abstract command write seq-------------------------------
class abstract_command_write_seq extends boot_base_seq;

  `uvm_object_utils(abstract_command_write_seq)

  jtag_txn req;

  function new(string name = "abstract_command_write_seq");
    super.new(name);
  endfunction

  task body();

//-------------------------------------------------------------
	boot_flow_seq boot_seq;

    boot_seq = boot_flow_seq::type_id::create("boot_seq");

    boot_seq.start(m_sequencer);
//--------------------------------------------------------------


    req = jtag_txn::type_id::create("req");
    //-------------------------------------------------------
    // STEP-1 : Enable Debug Module
    //-------------------------------------------------------
    start_item(req);
      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h10;           // DMCONTROL
      req.data  = 32'h0000_0001;   // dmactive
    finish_item(req);

    //-------------------------------------------------------
    // STEP-2 : Halt Hart
    //-------------------------------------------------------
    start_item(req);
      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h10;
      req.data  = 32'h8000_0001;   // haltreq + dmactive
    finish_item(req);

	//-------------------------------------------------------
	// Reading hart status whether its halted or running
	//-------------------------------------------------------	
	start_item(req);
      req.instr = 5'h11;
      req.op    = 2'b01; // read status
      req.addr  = 7'h11;
    finish_item(req);

	//-------------------------------------------------------
    //  resume Hart
    //-------------------------------------------------------
    start_item(req);
      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h10;
      req.data  = 32'h4000_0001;   // resumereq + dmactive
    finish_item(req);

	/*
    //-------------------------------------------------------
    // STEP-3 : data[0]
    //-------------------------------------------------------
    start_item(req);
      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h04;           // data0
      req.data  = 32'h12345678;    // Example
    finish_item(req);


    //-------------------------------------------------------
    // STEP-4 : Execute ACE
    //-------------------------------------------------------
    start_item(req);
      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h17;           // COMMAND
      req.data  = 32'h00030341;    // Example Abstract Command
    finish_item(req);

    //-------------------------------------------------------
    // Wait for command completion
    //-------------------------------------------------------
	*/

  endtask

endclass


`endif



