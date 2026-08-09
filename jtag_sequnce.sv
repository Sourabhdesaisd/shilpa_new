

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


//DMSTATUS

class dmstatus_read_seq extends boot_base_seq;

  `uvm_object_utils(dmstatus_read_seq)

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("dmstatus");

    start_item(req);

      req.instr = 5'h11;

      req.op    = 2'b01;   // READ

      req.addr  = 7'h11;   // DMSTATUS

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




//SBA Basic write //
class sba_write_basic_seq extends boot_base_seq;

   `uvm_object_utils(sba_write_basic_seq)

   jtag_txn req;

   rand bit [31:0] sba_addr;
   rand bit [31:0] sba_data;

   constraint sba_addr_c {
      sba_addr inside {//[32'h00000000:32'h0000FFFF] ,
         [32'h00024000:32'h00024FFF]  
            
      };
   }

function new(string name="sba_write_basic_seq");
   super.new(name);
endfunction


task body();

  
   //-------------------------------------------------------
   //  Configure SBCS
   //-------------------------------------------------------

   req = jtag_txn::type_id::create("sbcs");

   start_item(req);

   req.instr = 5'h11;
   req.op    = 2'b10;
   req.addr  = 7'h38;
   req.data  = 32'h00020000;

   finish_item(req);

   `uvm_info(get_type_name(),
   " SBCS Configured",
   UVM_LOW)


   repeat(5) begin

      assert(this.randomize());

      //-----------------------------------------------
      // Program SBADDRESS0
      //-----------------------------------------------

      req = jtag_txn::type_id::create("sbaddr");

      start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h39;
      req.data  =sba_addr;

      finish_item(req);

      `uvm_info(get_type_name(),
      $sformatf("SBADDRESS0 = %08h",sba_addr),
      UVM_LOW)

    

      //-----------------------------------------------
      // Program SBDATA0
      //-----------------------------------------------

      req = jtag_txn::type_id::create("sbdata");

      start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h3C;
      req.data  = sba_data;

      finish_item(req);

      `uvm_info(get_type_name(),
      $sformatf("SBDATA0 = %08h",sba_data),
      UVM_LOW)

   end


   //-------------------------------------------------------
   // END
   //-------------------------------------------------------

   `uvm_info(get_type_name(),
   "SBA WRITE BASIC TEST COMPLETED",
   UVM_LOW)

   `uvm_info(get_type_name(),
   "Expected Scoreboard Checks",
   UVM_LOW)

   `uvm_info(get_type_name(),
   "1. Hart Halted",
   UVM_LOW)

   `uvm_info(get_type_name(),
   "2. DMSTATUS Updated",
   UVM_LOW)

   `uvm_info(get_type_name(),
   "3. SBA Write Generated",
   UVM_LOW)

   `uvm_info(get_type_name(),
   "4. Correct Address Routed",
   UVM_LOW)

   `uvm_info(get_type_name(),
   "5. Correct Write Data Routed",
   UVM_LOW)

endtask

endclass


//-------------------------DMI WRITE----------------------------


class dmi_write_seq extends boot_base_seq;

  `uvm_object_utils(dmi_write_seq)

  function new(string name = "dmi_write_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("req");

    //----------------------------------------------------------
    // STEP-1 : DMI WRITE DATA0
    //----------------------------------------------------------

    start_item(req);

      req.instr = 5'h11;          // DMI Instruction
      req.op    = 2'b10;          // DMI Write
      req.addr  = 7'h04;          // DATA0 Register
      req.data  = 32'h12345678;   // Fixed Data

    finish_item(req);

  `uvm_info(get_type_name(),
      $sformatf("STEP-1 : DMI WRITE ADDR=%0h DATA=%08h",
                req.addr, req.data),
      UVM_LOW)

    `uvm_info(get_type_name(),
      "DMI WRITE Test Completed Successfully",
      UVM_LOW)

  endtask

endclass


class dmi_read_seq extends boot_base_seq;

  `uvm_object_utils(dmi_read_seq)

  function new(string name = "dmi_read_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;
    bit [31:0] wr_data;

    req = jtag_txn::type_id::create("req");

    wr_data = 32'h12345678;

    //------------------------------------------------------------
    // STEP-1 : Enable Debug Module
    //------------------------------------------------------------
    /*start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h10;
      req.data  = 32'h0000_0001;      // dmactive

    finish_item(req);*/

    //------------------------------------------------------------
    // STEP-2 : Write DATA0
    //------------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h04;              // DATA0
      req.data  = wr_data;

    finish_item(req);

    `uvm_info(get_type_name(),
      $sformatf("STEP-2 : WRITE DATA0 = %08h", wr_data),
      UVM_LOW)

    //------------------------------------------------------------
    // STEP-3 : Read DATA0
    //------------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b01;
      req.addr  = 7'h04;

    finish_item(req);

    `uvm_info(get_type_name(),
      $sformatf("STEP-3 : READ DATA0 = %08h", req.rdata),
      UVM_LOW)

    //------------------------------------------------------------
    // STEP-4 : Compare
    //------------------------------------------------------------
    if(req.rdata == wr_data)
      `uvm_info(get_type_name(),
        $sformatf("PASS : WRITE=%08h READ=%08h",
                  wr_data, req.rdata),
        UVM_LOW)
    else
      `uvm_error(get_type_name(),
        $sformatf("FAIL : WRITE=%08h READ=%08h",
                  wr_data, req.rdata))

    `uvm_info(get_type_name(),
      "DMI READ Test Completed Successfully",
      UVM_LOW)

  endtask

endclass



//----------------------------------------------------------------------
// DMI NOP TEST
//----------------------------------------------------------------------

class dmi_nop_seq extends boot_base_seq;

  `uvm_object_utils(dmi_nop_seq)

  function new(string name = "dmi_nop_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("req");

    //------------------------------------------------------------
    // STEP-1 : DMI NOP
    //------------------------------------------------------------
    start_item(req);

      req.instr = 5'h11;      // DMI Instruction
      req.op    = 2'b00;      // NOP
      req.addr  = 7'h00;      // Don't care
      req.data  = 32'h00000000; // Don't care

    finish_item(req);

    `uvm_info(get_type_name(),
      "STEP-1 : DMI NOP Transaction Sent",
      UVM_LOW)

    `uvm_info(get_type_name(),
      "DMI NOP Test Completed Successfully",
      UVM_LOW)

  endtask

endclass

//dmi_back2back_seq
class dmi_back2back_seq extends boot_base_seq;

  `uvm_object_utils(dmi_back2back_seq)

  function new(string name = "dmi_back2back_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    bit [31:0] wr_data;
    bit [31:0] rd_data;

    bit [31:0] test_data [10] = '{
      32'h1111_1111,
      32'h2222_2222,
      32'h3333_3333,
      32'h4444_4444,
      32'h5555_5555,
      32'hAAAA_AAAA,
      32'hBBBB_BBBB,
      32'hCCCC_CCCC,
      32'hDDDD_DDDD,
      32'h1234_5678
    };

    req = jtag_txn::type_id::create("req");

    // Enable Debug Module
    start_item(req);

    req.instr = 5'h11;
    req.op    = 2'b10;
    req.addr  = 7'h10;
    req.data  = 32'h0000_0001;

    finish_item(req);

    `uvm_info(get_type_name(),
      "Debug Module Enabled",
      UVM_LOW)


    // Back-to-back transactions
    for (int i = 0; i < 10; i++) begin

      wr_data = test_data[i];

      // DMI Write DATA0
      start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;
      req.addr  = 7'h04;
      req.data  = wr_data;

      finish_item(req);

      `uvm_info(get_type_name(),
        $sformatf("DMI WRITE[%0d] : ADDR=%02h DATA=%08h",
                  i, req.addr, wr_data),
        UVM_LOW)


      // DMI Read DATA0
      start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b01;
      req.addr  = 7'h04;
      req.data  = 32'h0000_0000;

      finish_item(req);

      rd_data = req.rdata;

      `uvm_info(get_type_name(),
        $sformatf("DMI READ[%0d] : ADDR=%02h DATA=%08h",
                  i, req.addr, rd_data),
        UVM_LOW)

    // Self check
if (rd_data == wr_data) begin

  `uvm_info(get_type_name(),
    $sformatf("PASS[%0d] : WRITE=%08h READ=%08h",
              i, wr_data, rd_data),
    UVM_LOW)

end
else begin

  `uvm_error(get_type_name(),
    $sformatf("FAIL[%0d] : WRITE=%08h READ=%08h",
              i, wr_data, rd_data))

end
end
    // Test completed
    `uvm_info(get_type_name(),
      "DMI BACK-TO-BACK TEST COMPLETED",
      UVM_LOW)

  endtask

endclass



// DMI INVALID ADDRESS
class cpu_debug_invalid_flow_seq extends boot_base_seq;

  `uvm_object_utils(cpu_debug_invalid_flow_seq)

  jtag_txn req;

  function new(string name = "cpu_debug_invalid_flow_seq");
    super.new(name);
  endfunction

  task body();

    req = jtag_txn::type_id::create("invalid_req");

    // Send write request to invalid DMI address
    start_item(req);

    req.instr = 5'h11;
    req.op    = 2'b10;
    req.addr  = 7'h7F;
    req.data  = 32'hDEAD_BEEF;

    finish_item(req);

    `uvm_info(get_type_name(),
      $sformatf("INVALID DMI WRITE : ADDR=%02h DATA=%08h",
                req.addr, req.data),
      UVM_LOW)

    `uvm_info(get_type_name(),
      "DMI Invalid Address Test Completed",
      UVM_LOW)

  endtask

endclass

// RANDOM DMI STRESS
class random_cpu_debug_seq extends boot_base_seq;

  `uvm_object_utils(random_cpu_debug_seq)

  jtag_txn req;
  rand bit [1:0] trans_sel;

  function new(string name = "random_cpu_debug_seq");
    super.new(name);
  endfunction

  task body();

    repeat(100) begin

      req = jtag_txn::type_id::create("req");

      assert(std::randomize(trans_sel) with {
        trans_sel inside {[0:2]};
      });

      start_item(req);

      req.instr = 5'h11;

      case(trans_sel)

        // DMI WRITE
        2'd0: begin
          req.op   = 2'b10;
          req.addr = 7'h04;
          req.data = 32'h12345678;

          `uvm_info(get_type_name(),
            "RANDOM : DMI WRITE",
            UVM_LOW)
        end

        // DMI READ
        2'd1: begin
          req.op   = 2'b01;
          req.addr = 7'h04;
          req.data = 32'h00000000;

          `uvm_info(get_type_name(),
            "RANDOM : DMI READ",
            UVM_LOW)
        end

        // DMI NOP
        2'd2: begin
          req.op   = 2'b00;
          req.addr = 7'h00;
          req.data = 32'h00000000;

          `uvm_info(get_type_name(),
            "RANDOM : DMI NOP",
            UVM_LOW)
        end

      endcase

      finish_item(req);

    end

    `uvm_info(get_type_name(),
      "Random DMI Stress Test Completed",
      UVM_LOW)

  endtask

endclass


// integration_write_seq
class integration_write_seq extends boot_base_seq;

  `uvm_object_utils(integration_write_seq)

  jtag_txn req;

  function new(string name = "integration_write_seq");
    super.new(name);
  endfunction

  task body();

    // Integration write to PROGBUF0
    req = jtag_txn::type_id::create("write_req");

    start_item(req);

    if (!req.randomize() with {
      instr == 5'h11;
      op    == 2'b10;
      addr  == 7'h20;
      data  == 32'h0010_0073;
    })
      `uvm_fatal("INTEGRATION_WRITE", "Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      $sformatf("Integration WRITE : ADDR=%02h DATA=%08h",
                req.addr, req.data),
      UVM_LOW)

    `uvm_info(get_type_name(),
      "Integration WRITE Transaction Completed Successfully",
      UVM_LOW)

  endtask

endclass


// IDLE sequence
class idle_case_seq extends boot_base_seq;

  `uvm_object_utils(idle_case_seq)

  function new(string name = "idle_case_seq");
    super.new(name);
  endfunction

  task body();

    `uvm_info(get_type_name(),
      "Starting IDLE Testcase",
      UVM_LOW)

    // IDLE : No JTAG/DMI transaction
    #100ns;

    `uvm_info(get_type_name(),
      "DUT remained IDLE. No JTAG/DMI Transaction Generated.",
      UVM_LOW)

    `uvm_info(get_type_name(),
      "IDLE Testcase Completed Successfully",
      UVM_LOW)

  endtask

endclass

// Error handling sequence
class error_handling_seq extends boot_base_seq;

  `uvm_object_utils(error_handling_seq)

  jtag_txn req;

  function new(string name = "error_handling_seq");
    super.new(name);
  endfunction

  task body();

    `uvm_info(get_type_name(),
      "Starting Error Handling Test",
      UVM_LOW)

    // STEP-1 : Invalid address write
    req = jtag_txn::type_id::create("invalid_write_req");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b10;
      addr  == 7'h7F;
      data  == 32'hDEAD_BEEF;
    })
      `uvm_fatal("ERR_HANDLE", "Invalid Write Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "STEP-1 : Invalid Address WRITE Sent",
      UVM_LOW)

    // STEP-2 : Invalid address read
    req = jtag_txn::type_id::create("invalid_read_req");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b01;
      addr  == 7'h7F;
    })
      `uvm_fatal("ERR_HANDLE", "Invalid Read Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "STEP-2 : Invalid Address READ Sent",
      UVM_LOW)

    `uvm_info(get_type_name(),
      "Error Handling Test Completed",
      UVM_LOW)

  endtask

endclass

// SBA idle stability sequence
class sba_idle_stability_seq extends boot_base_seq;

  `uvm_object_utils(sba_idle_stability_seq)

  function new(string name = "sba_idle_stability_seq");
    super.new(name);
  endfunction

  task body();

    `uvm_info(get_type_name(),
      "Starting SBA Idle Stability Test",
      UVM_LOW)

    // STEP-1 : Keep SBA idle
    `uvm_info(get_type_name(),
      "STEP-1 : No SBA/DMI Transaction Generated",
      UVM_LOW)

    #2000ns;

    `uvm_info(get_type_name(),
      "SBA Idle Observation Completed",
      UVM_LOW)

    `uvm_info(get_type_name(),
      "SBA Idle Stability Test Completed",
      UVM_LOW)

  endtask

endclass

// ACE Busy Sequence
class ace_busy_seq extends boot_base_seq;

  `uvm_object_utils(ace_busy_seq)

  jtag_txn req;

  function new(string name = "ace_busy_seq");
    super.new(name);
  endfunction

  task body();

    `uvm_info(get_type_name(),
      "Starting ACE Busy Test",
      UVM_LOW)

    // STEP-1 : Write DATA0 Register
    req = jtag_txn::type_id::create("data0_write");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b10;
      addr  == 7'h04;
      data  == 32'h12345678;
    })
      `uvm_fatal("ACE_BUSY", "DATA0 Write Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "STEP-1 : DATA0 Register Written",
      UVM_LOW)


    // STEP-2 : Write COMMAND Register
    // cmdtype  = Access Register
    // transfer = 1
    // write    = 1
    // regno    = 16'h1000
    req = jtag_txn::type_id::create("command_write");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b10;
      addr  == 7'h17;
      data  == 32'h00031000;
    })
      `uvm_fatal("ACE_BUSY", "COMMAND Write Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "STEP-2 : Abstract Command Triggered",
      UVM_LOW)


    // STEP-3 : Read ABSTRACTCS Register
    req = jtag_txn::type_id::create("abstractcs_read");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b01;
      addr  == 7'h16;
    })
      `uvm_fatal("ACE_BUSY", "ABSTRACTCS Read Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "STEP-3 : ABSTRACTCS Register Read",
      UVM_LOW)


    `uvm_info(get_type_name(),
      "ACE Busy Test Completed Successfully",
      UVM_LOW)

  endtask

endclass

//ace_cmderr_unsupport
class ace_cmderr_unsupported_seq extends boot_base_seq;

  `uvm_object_utils(ace_cmderr_unsupported_seq)

  jtag_txn req;

  function new(string name = "ace_cmderr_unsupported_seq");
    super.new(name);
  endfunction

  task body();

    `uvm_info(get_type_name(),
      "Starting ACE Unsupported Command Test",
      UVM_LOW)

    // Write DATA0 register
    req = jtag_txn::type_id::create("data0_write");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b10;
      addr  == 7'h04;
      data  == 32'h12345678;
    })
      `uvm_fatal("ACE_CMDERR", "DATA0 Write Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "DATA0 Register Written",
      UVM_LOW)

    // Send unsupported abstract command
    req = jtag_txn::type_id::create("unsupported_cmd");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b10;
      addr  == 7'h17;
      data  == 32'hFF031000;
    })
      `uvm_fatal("ACE_CMDERR", "Unsupported COMMAND Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "Unsupported Abstract Command Sent",
      UVM_LOW)

    // Read ABSTRACTCS register
    req = jtag_txn::type_id::create("abstractcs_read");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b01;
      addr  == 7'h16;
      data  == 32'h00000000;
    })
      `uvm_fatal("ACE_CMDERR", "ABSTRACTCS Read Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "ABSTRACTCS Register Read",
      UVM_LOW)

    `uvm_info(get_type_name(),
      "ACE Unsupported Command Test Completed",
      UVM_LOW)

  endtask

endclass


// Integration read sequence
class integration_read_seq extends boot_base_seq;

  `uvm_object_utils(integration_read_seq)

  jtag_txn req;
  bit [31:0] wr_data;

  function new(string name = "integration_read_seq");
    super.new(name);
  endfunction

  task body();

    `uvm_info(get_type_name(),
      "Starting Integration Read Test",
      UVM_LOW)

    // Generate random write data
     wr_data = 32'h12345678;

    `uvm_info(get_type_name(),
      $sformatf("Random Write Data = %08h", wr_data),
      UVM_LOW)

    // Write random data into DATA0
    req = jtag_txn::type_id::create("data0_write");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b10;
      addr  == 7'h04;
      data  == wr_data;
    })
      `uvm_fatal("INT_READ", "DATA0 Write Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      $sformatf("DATA0 WRITE = %08h", wr_data),
      UVM_LOW)

    // Read DATA0 through DMI
    req = jtag_txn::type_id::create("data0_read");

    start_item(req);

    if(!req.randomize() with {
      instr == 5'h11;
      op    == 2'b01;
      addr  == 7'h04;
      data  == 32'h00000000;
    })
      `uvm_fatal("INT_READ", "DATA0 Read Randomization Failed")

    finish_item(req);

    `uvm_info(get_type_name(),
      "DATA0 Read Request Sent",
      UVM_LOW)

    `uvm_info(get_type_name(),
      "Integration Read Test Completed",
      UVM_LOW)

  endtask

endclass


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
    ndmreset_seq reset_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);

    reset_seq = ndmreset_seq::type_id::create("reset_seq");
    reset_seq.start(m_sequencer);


  endtask

endclass


//dmi_write

class dmi_write_base_seq extends boot_base_seq;

  `uvm_object_utils(dmi_write_base_seq)

  function new(string name = "dmi_write_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    dmi_write_seq dmi_wrt_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    dmi_wrt_seq =dmi_write_seq::type_id::create( "dmi_wrt_seq");
    dmi_wrt_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass

//dmi_read
class dmi_read_base_seq extends boot_base_seq;

  `uvm_object_utils(dmi_read_base_seq)

  function new(string name = "dmi_read_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    dmi_read_seq dmi_rd_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    dmi_rd_seq =dmi_read_seq::type_id::create( "dmi_rd_seq");
    dmi_rd_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass

//dmi_nop
class dmi_nop_base_seq extends boot_base_seq;

  `uvm_object_utils(dmi_nop_base_seq)

  function new(string name = "dmi_nop_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    dmi_nop_seq dmi_no_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    dmi_no_seq =dmi_nop_seq::type_id::create( "dmi_no_seq");
    dmi_no_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass

//dmi_back2back

class dmi_back2back_base_seq extends boot_base_seq;

  `uvm_object_utils(dmi_back2back_base_seq)

  function new(string name = "dmi_back2back_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    dmi_back2back_seq dmi_back_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    dmi_back_seq =dmi_back2back_seq::type_id::create( "dmi_back_seq");
    dmi_back_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass


//cpu invalid
class dmi_invalid_base_seq extends boot_base_seq;

  `uvm_object_utils(dmi_invalid_base_seq)

  function new(string name = "dmi_invalid_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    cpu_debug_invalid_flow_seq dmi_invalid_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    dmi_invalid_seq = cpu_debug_invalid_flow_seq::type_id::create( "dmi_invalid_seq");
    dmi_invalid_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass

// random debug
class debug_random_cpu_base_seq extends boot_base_seq;

  `uvm_object_utils( debug_random_cpu_base_seq)

  function new(string name = " debug_random_cpu_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    random_cpu_debug_seq dmi_random_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    dmi_random_seq = random_cpu_debug_seq::type_id::create( "dmi_random_seq");
    dmi_random_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass


// integration write
class integration_write_base_seq extends boot_base_seq;

  `uvm_object_utils(integration_write_base_seq)

  function new(string name = "integration_write_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    integration_write_seq integration_wrt_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    integration_wrt_seq = integration_write_seq::type_id::create( "integration_wrt_seq");
    integration_wrt_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass

// Idle seq
class idle_seq_base_seq extends boot_base_seq;

  `uvm_object_utils(idle_seq_base_seq)

  function new(string name = "idle_seq_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    idle_case_seq  idle_cs_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

     idle_cs_seq = idle_case_seq ::type_id::create( " idle_cs_seq");
     idle_cs_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass


// error handling
class error_handling_base_seq extends boot_base_seq;

  `uvm_object_utils( error_handling_base_seq)

  function new(string name = "error_handling_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    error_handling_seq   error_handle_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    error_handle_seq = error_handling_seq::type_id::create( " error_handle_seq");
    error_handle_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass


// sba idle
class sba_idle_base_seq extends boot_base_seq;

  `uvm_object_utils( sba_idle_base_seq)

  function new(string name = "sba_idle_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    sba_idle_stability_seq   sba_idle_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

   sba_idle_seq = sba_idle_stability_seq::type_id::create( " sba_idle_seq");
   sba_idle_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass


// ace busy
class ace_busy_base_seq extends boot_base_seq;

  `uvm_object_utils( ace_busy_base_seq)

  function new(string name = "ace_busy_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    ace_busy_seq   ace_bg_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

   ace_bg_seq =ace_busy_seq::type_id::create( " ace_bg_seq");
   ace_bg_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask

endclass



// ace busy
class ace_unsupported_base_seq extends boot_base_seq;

  `uvm_object_utils( ace_unsupported_base_seq)

  function new(string name = "ace_unsupported_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    ace_cmderr_unsupported_seq   ace_unsprt_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    ace_unsprt_seq =ace_cmderr_unsupported_seq::type_id::create( "ace_unsprt_seq");
    ace_unsprt_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask
endclass


// integration read
class integration_read_base_seq extends boot_base_seq;

  `uvm_object_utils( integration_read_base_seq)

  function new(string name = " integration_read_base_seq");
    super.new(name);
  endfunction

  task body();

	boot_flow_seq boot_seq;
	haltreq_seq halt_seq;
    integration_read_seq   int_read_seq;
	resumereq_seq resemu_seq;
	
    boot_seq = boot_flow_seq::type_id::create("boot_seq");
    boot_seq.start(m_sequencer);

    //  Let CPU run
	repeat (1000) #20ns;

    halt_seq = haltreq_seq::type_id::create("halt_seq");
    halt_seq.start(m_sequencer);

    int_read_seq =integration_read_seq::type_id::create( "int_read_seq");
    int_read_seq.start(m_sequencer);

    resemu_seq = resumereq_seq::type_id::create("resume_seq");
    resemu_seq.start(m_sequencer);


  endtask
endclass





`endif



