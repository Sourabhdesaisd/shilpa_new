/*
class jtag_base_seq extends uvm_sequence #(jtag_txn);

  `uvm_object_utils(jtag_base_seq)

  function new(string name="jtag_base_seq");
    super.new(name);
  endfunction

endclass

//```````````````````````` WRITE SEQUENCE`````````````````````````````//

class dmi_write_seq extends jtag_base_seq;

  `uvm_object_utils(dmi_write_seq)

  function new(string name="dmi_write_seq");
    super.new(name);
  endfunction

task body();

  jtag_txn req;

  bit [6:0] addr_q[$] = '{ 7'h10,7'h20,7'h21,7'h22,7'h23,7'h24,7'h25,7'h26,7'h27,7'h28,7'h29,7'h2A,7'h2B,7'h2C,
    7'h2D,
    7'h2E,
    7'h2F,
    7'h17,
    7'h18 };



  foreach(addr_q[i]) begin

    req = jtag_txn::type_id::create("req");

    start_item(req);

    assert(req.randomize() with {

      instr == 5'h11;

      op == 2'b10;

      addr == addr_q[i];
if (addr==7'h10)
    data inside { 32'h80000001};

    if (addr==7'h17)
        data inside { 32'h0002100A};


    });

    finish_item(req);

    `uvm_info("SEQ",$sformatf("WRITE ADDR=%0h DATA=%0h",req.addr,req.data),  UVM_MEDIUM)

  end

endtask


  

endclass

//````````````````````````````````````` READ SEQUENCE````````````````````````//

class dmi_read_seq extends jtag_base_seq;
  `uvm_object_utils(dmi_read_seq)

  function new(string name="dmi_read_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;
repeat(16) begin

req = jtag_txn::type_id::create("req");

    start_item(req);

if (!req.randomize() with {
      instr == 5'h11;
      op    == 2'b01;          // READ
      addr inside {7'h10,[7'h20:7'h2F],7'h17};
    })
    
    `uvm_fatal("SEQ", "Randomisation failed in dmi_read_seq")
    

    finish_item(req);
    `uvm_info("SEQ",$sformatf("READ: addr=%0h data=%0h", req.addr, req.rdata), UVM_MEDIUM)
end
  endtask

endclass



//````````````````````````````````FSM_SEQUNCE``````````````````````````//

class jtag_fsm_seq extends jtag_base_seq;

 `uvm_object_utils(jtag_fsm_seq)

  function new(string name="jtag_fsm_seq");
    super.new(name);
  endfunction

   task body();
    jtag_txn req;
    repeat (10) begin
      `uvm_create(req)
      if (!req.randomize())
        `uvm_fatal("SEQ", "Randomisation failed in jtag_fsm_seq")
      `uvm_send(req)
    end
  endtask
endclass

//````````````````````````````````````````WRITE_READ_SEQUNCE``````````````````````````````//
class dmi_write_read_seq extends jtag_base_seq;

  `uvm_object_utils(dmi_write_read_seq)

  function new(string name="dmi_write_read_seq");
    super.new(name);
  endfunction

  task body();

    dmi_write_seq w;
    
    dmi_read_seq  r;

    w = dmi_write_seq::type_id::create("w");
    
    r = dmi_read_seq::type_id::create("r");

    `uvm_info("SEQ", "WRITE followed by READ", UVM_MEDIUM)
   w.start(m_sequencer);
    r.start(m_sequencer);
    

  endtask
endclass

//````````````````````````````BACK_TO_BACK Write_read_SEqunce`````````````````````````//


class write_read_seq extends jtag_base_seq;

  `uvm_object_utils(write_read_seq)
  int intQ[$];
  int tmp;

  function new(string name="write_read_seq");
    super.new(name);
  endfunction

  task body();
    jtag_txn req;
 req = jtag_txn::type_id::create("req");

        // ---  writes ---
    repeat (50) begin
       start_item(req);
     
    if (!req.randomize() with {

    instr == 5'h11;

    op == 2'b10;

    addr inside { [7'h04 : 7'h0F],   // data0-data11

      [7'h10 : 7'h12],   // dmcontrol/dmstatus/hartinfo

      [7'h16 : 7'h18],   // abstractcs/command/abstractauto

      [7'h20 : 7'h2F],   // progbuf0-15

       7'h40 };

    
    // dmcontrol (0x10)
  
    if(addr == 7'h10)

      data inside {32'h00000001, // dmactive

        32'h80000001, // haltreq

        32'h40000001, // resumereq

        32'hC0000001, // halt+resume

        32'h20000001, // hartreset

        32'h10000001, // ackhavereset

        32'h00000041, // hartsel=1

        32'h00000081, // hartsel=2

        32'h000003C1, // hartsel=15

        32'h00000003, // ndmreset

        32'h04000001, // hasel

        32'h00000009, // setresethaltreq

        32'h00000005, // clrresethaltreq

        32'h00000000, // dm reset

        32'h08000031  // reserved bits test

      };

    if(addr == 7'h11)

      data == 32'h0;



    // hartinfo (0x12)
    // READ ONLY

    if(addr == 7'h12)

      data == 32'h0;


    // abstractcs (0x16)

    if(addr == 7'h16)

      data inside {32'h00000700, 32'h00000800, 32'h00000000  };


     if(addr == 7'h17)

        data inside {32'h00221001, // Read x1

      32'h00231001, // Write x1

      32'h0022100A, // Read x10

      32'h0023100A, // Write x10

      32'h00221000, // Read x0

      32'h0022101F, // Read x31

32'h00220300, // Read mstatus

      32'h00220341, // Read mepc

      32'h00220342, // Read mcause
      
32'h00221040, // Read PC

 32'hFFFFFFFF, // Illegal command

      32'hFF221001, // Unsupported cmdtype

      32'h0022FFFF, // Invalid regno

      32'h00721001  // Unsupported size

    };



    
    // abstractauto (0x18)
    
    if(addr == 7'h18)

      data inside {32'h00000000,32'h00000001,32'h00000003,
        32'h00010000,32'h00030000,32'h00000FFF,32'hFFFF0000

      };


   
    // progbuf0-15 (0x20-0x2F)
    // VALID RISC-V OPCODES any risc-v ISA instruction 32bit
    

    if(addr inside {[7'h20 : 7'h2F]})

      data inside {32'h00100073, // EBREAK

        32'h00000013, // NOP

        32'h00B50533, // ADD

        32'h0005A503, // LW

        32'h00A5A023, // SW

        32'h00150513, // ADDI

        32'h12345537, // LUI

        32'h30002573, // CSRR

        32'h30051073, // CSRW

        32'h00000000  
      };


    if(addr == 7'h40)

      data ==32'h12312311;})
          
`uvm_fatal("SEQ", "Randomisation failed (write phase)")
      
      intQ.push_back(req.addr);
       finish_item(req);

`uvm_info("SEQ", $sformatf("WRITE addr=%0h  data=%0h",req.addr, req.data), UVM_MEDIUM)
    end
 
    // ---------------------- read --------------//
    repeat(50) begin
    start_item(req);
    tmp=intQ.pop_front();
    if (!req.randomize() with {
      op   == 2'b01;                            // READ  
      addr ==tmp; }) 
        
`uvm_fatal("SEQ", "Randomisation failed (read phase)")finish_item(req);
`uvm_info("SEQ", $sformatf("READ REQUEST SENT  addr=%0h", req.addr), UVM_MEDIUM)
 

`uvm_info("SEQ", $sformatf("READ DATA RECEIVED = %0h", req.rdata), UVM_MEDIUM)
    end
  endtask


endclass

///////////////////////////////MULTIWRITE_READ_SEQUNCE/////////////////////////


class multi_write_then_read_seq extends jtag_base_seq;

  `uvm_object_utils(multi_write_then_read_seq)
  int intQ[$];
  int tmp;

  function new(string name="multi_write_then_read_seq");
    super.new(name);
  endfunction

  task body();
    jtag_txn req;
 req = jtag_txn::type_id::create("req");

        // ---  writes ---
    repeat (20) begin
       start_item(req);
      if (!req.randomize() with {
        op   == 2'b10;                          // WRITE
       
        addr inside {[7'h04:7'h0F],7'h12,[7'h20 : 7'h2F]};})

`uvm_fatal("SEQ", "Randomisation failed (write phase)")
      
      intQ.push_back(req.addr);
       finish_item(req);

`uvm_info("SEQ", $sformatf("WRITE addr=%0h  data=%0h",req.addr, req.data), UVM_MEDIUM)
    end
 
    // ---  read ---

    repeat(20) begin
    start_item(req);
    tmp=intQ.pop_front();
    if (!req.randomize() with {
      op   == 2'b01;                            // READ  
      addr ==tmp;
     // addr inside {7'h10,7'h01};
    }) 
        `uvm_fatal("SEQ", "Randomisation failed (read phase)")finish_item(req);
    `uvm_info("SEQ", $sformatf("READ REQUEST SENT  addr=%0h", req.addr), UVM_MEDIUM)
 
    // capture response
    `uvm_info("SEQ", $sformatf("READ DATA RECEIVED = %0h", req.rdata), UVM_MEDIUM)
    end
  endtask


endclass




//```````````````````````````DMI_RANDOM_SEQUNCE```````````````````````//

class dmi_random_seq extends jtag_base_seq;
  `uvm_object_utils(dmi_random_seq)
  function new(string name="dmi_random_seq");
    super.new(name);
  endfunction

 task body();
    jtag_txn req;
    repeat (50) begin
      req = jtag_txn::type_id::create("req");
      start_item(req);
     if(!req.randomize() with {

          instr == 5'h11;

          op inside {2'b10, 2'b01}; })
        
        `uvm_fatal("SEQ", "Randomisation failed in dmi_random_seq")
      finish_item(req);
      `uvm_info("SEQ", $sformatf("RANDOM: addr=%0h  data=%0h  instr=%0h  op=%0b",
                req.addr, req.data, req.instr, req.op), UVM_MEDIUM)
    end
  endtask
endclass

//`````````````````````DMIBURST_WRITE_SEQUNCE`````````````````````//

class dmi_burst_write_seq extends jtag_base_seq;
 
  `uvm_object_utils(dmi_burst_write_seq)
 
  function new(string name = "dmi_burst_write_seq");
    super.new(name);
  endfunction
 
  task body();
    jtag_txn req;
    repeat (20) begin
      req = jtag_txn::type_id::create("req");
      start_item(req);
     if(!req.randomize() with {
          instr == 5'h11;
          op    == 2'b10;})

`uvm_fatal("SEQ", "Randomisation failed in dmi_burst_write_seq")
      finish_item(req);
    end
  endtask
 
endclass


//```````````````````````````````DMI_READ_ONLY````````````````````//

class dmi_read_only_seq extends jtag_base_seq;
 
  `uvm_object_utils(dmi_read_only_seq)
 
  function new(string name = "dmi_read_only_seq");
    super.new(name);
  endfunction
 
  task body();
    jtag_txn req;
    repeat (10) begin
      req = jtag_txn::type_id::create("req");
      start_item(req);
      if (!req.randomize() with {
        op == 2'b01;              // READ 
      }) 

`uvm_fatal("SEQ", "Randomisation failed in dmi_read_only_seq")
      finish_item(req);

`uvm_info("SEQ", $sformatf("READ ONLY: addr=%0h  rdata=%0h", req.addr, req.rdata), UVM_MEDIUM)
    end
  endtask
 
endclass

//``````````````````````````````WRITE_TO_SAME_ADDRES```````````````````````//

class dmi_same_addr_seq extends jtag_base_seq;
 
  `uvm_object_utils(dmi_same_addr_seq)
 
  function new(string name = "dmi_same_addr_seq");
    super.new(name);
  endfunction
 
  task body();
    jtag_txn req;
    repeat (20) begin
      `uvm_create(req)
      if(!req.randomize() with {

          instr == 5'h11;
          addr  == 7'h10;
          op inside {2'b01, 2'b10};

      }) 
          `uvm_fatal("SEQ", "Randomisation failed in dmi_same_addr_seq")
      `uvm_send(req)
      `uvm_info("SEQ", $sformatf("SAME ADDR: op=%0b  data=%0h",
                req.op, req.data), UVM_MEDIUM)
    end
  endtask
 
endclass


//``````````````````````IDCODE```````````````````````````````````//

class idcode_seq extends jtag_base_seq;

  `uvm_object_utils(idcode_seq)

  function new(string name="idcode_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("req");

    start_item(req);

    req.instr = 5'h01;

    finish_item(req);

    `uvm_info("SEQ", "IDCODE INSTRUCTION ISSUED",UVM_MEDIUM)

  endtask

endclass


//```````````````````````````````````Bypass`````````````````````````````//

class bypass_seq extends jtag_base_seq;

  `uvm_object_utils(bypass_seq)

  function new(string name="bypass_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("req");

    start_item(req);

    req.instr = 5'h1F;

    finish_item(req);

`uvm_info("SEQ", "BYPASS INSTRUCTION ISSUED",UVM_MEDIUM)

  endtask

endclass



//```````````````````````````````Random IR_value````````````````````````````````````````//

class random_ir_seq extends jtag_base_seq;

  `uvm_object_utils(random_ir_seq)

  bit [4:0] prev_instr;

  function new(string name="random_ir_seq");
    super.new(name);
  endfunction


  task body();

    jtag_txn req;

    prev_instr = 5'hxx;

repeat(50) begin

      req = jtag_txn::type_id::create("req");

      start_item(req);

      assert(req.randomize() with { instr inside {5'h01, 5'h11, 5'h1F};

                 if(instr == 5'h11)

                op inside {2'b01, 2'b10};
                else
                     op == 2'b00; })

                else

        `uvm_fatal("SEQ","Randomization failed in random_ir_switch_seq")
      

      finish_item(req);
    end
    endtask
    endclass


//````````````````````````````````Illegal`````````````````````````````//

class illegal_instr_seq extends jtag_base_seq;

  `uvm_object_utils(illegal_instr_seq)

  function new(string name="illegal_instr_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    repeat(20) begin

      req = jtag_txn::type_id::create("req");

      start_item(req);

      if(!req.randomize() with {

          !(instr inside {5'h01,5'h11,5'h1F});

      })
        `uvm_fatal("SEQ","ILLEGAL INSTR RANDOMIZATION FAILED")

      finish_item(req);

      `uvm_info("SEQ", $sformatf("ILLEGAL INSTR = %0",req.instr), UVM_MEDIUM)

    end

  endtask

endclass

class dmi_wr_rd_seq extends jtag_base_seq;

  `uvm_object_utils(dmi_wr_rd_seq)

  function new(string name="dmi_wr_rd_seq");
    super.new(name);
  endfunction


  task body();

    jtag_txn wr_req;
    jtag_txn rd_req;

    bit [6:0] wr_addr;

    repeat(20) begin

           // WRITE
      

      wr_req = jtag_txn::type_id::create("wr_req");

      start_item(wr_req);

      assert(wr_req.randomize() with {

        instr == 5'h11;

        op == 2'b10;

        addr inside {

          [7'h04 : 7'h0F],
           7'h10,
           7'h16,
           7'h18,
          [7'h20 : 7'h2F]

        };

      });

      finish_item(wr_req);

      // STORE WRITE ADDRESS

      wr_addr = wr_req.addr;

      `uvm_info("SEQ",$sformatf("WRITE ADDR=%0h DATA=%0h", wr_req.addr,wr_req.data),UVM_MEDIUM)


      

      if(wr_addr != 7'h17) begin

        rd_req = jtag_txn::type_id::create("rd_req");

        start_item(rd_req);

        assert(rd_req.randomize() with {

          instr == 5'h11;

          op == 2'b01;

          addr == wr_addr;

        });

        finish_item(rd_req);
  `uvm_info("SEQ",$sformatf("READ ADDR=%0h RDATA=%0h",rd_req.addr,rd_req.rdata),UVM_MEDIUM)

      end

    end

  endtask

endclass
*/



`ifndef JTAG_BOOT_SEQUENCE_SV
`define JTAG_BOOT_SEQUENCE_SV



class boot_base_seq extends uvm_sequence #(jtag_txn);

  `uvm_object_utils(boot_base_seq)

  function new(string name="boot_base_seq");
    super.new(name);
  endfunction

endclass



// CPU HALT


class cpu_halt_seq extends boot_base_seq;

  `uvm_object_utils(cpu_halt_seq)

  function new(string name="cpu_halt_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("halt_req");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      //  DMCONTROL ADDRESS
      req.addr  = 7'h10;

      //  HALTREQ VALUE
      req.data  = 32'h8000_0001;


    finish_item(req);

    req = jtag_txn::type_id::create("resume_req");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      //  DMCONTROL ADDRESS
      req.addr  = 7'h10;

      //  RESUMEREQ VALUE
      req.data  = 32'h4000_0000;

    finish_item(req);

req = jtag_txn::type_id::create("resume_req");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      //  DMCONTROL ADDRESS
      req.addr  = 7'h10;

      //  RESUMEREQ VALUE
      req.data  = 32'h4000_0000;

    finish_item(req);req = jtag_txn::type_id::create("resume_req");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      //  DMCONTROL ADDRESS
      req.addr  = 7'h10;

      //  RESUMEREQ VALUE
      req.data  = 32'h4000_0000;

    finish_item(req);

    $display(
"SEQ: instr=%h op=%h addr=%h data=%h",
req.instr,
req.op,
req.addr,
req.data
);

  endtask

endclass


class dmi_write_seq extends boot_base_seq;

  `uvm_object_utils(dmi_write_seq)

  function new(string name="dmi_write_seq");
    super.new(name);
  endfunction

task body();

  jtag_txn req;

  bit [6:0] addr_q[$] = '{ 7'h10,7'h20,7'h21,7'h22,7'h23,7'h24,7'h25,7'h26,7'h27,7'h28,7'h29,7'h2A,7'h2B,7'h2C,7'h2D, 7'h2E,    7'h2F,    7'h17,    7'h18 };

  foreach(addr_q[i]) begin

    req = jtag_txn::type_id::create("req");

    start_item(req);

    assert(req.randomize() with {

      instr == 5'h11;

      op == 2'b10;

      addr == addr_q[i];
if (addr==7'h10)
    data inside { 32'h80000001};

    if (addr==7'h17)
        data inside { 32'h0002100A};


    });

    finish_item(req);

    `uvm_info("SEQ",$sformatf("WRITE ADDR=%0h DATA=%0h",req.addr,req.data),  UVM_MEDIUM)

  end

endtask
endclass


// IMEM SINGLE WRITE

class imem_single_write_seq extends boot_base_seq;

  `uvm_object_utils(imem_single_write_seq)

  task body();

  jtag_txn req;

  // SBCS
  req = jtag_txn::type_id::create("sbcs");

  start_item(req);

  req.instr = 5'h11;
  req.op    = 2'b10;

  req.addr  = 7'h38;
  req.data  = 32'h00020000;

  finish_item(req);


  // SBADDRESS0

  req = jtag_txn::type_id::create("sbaddr");

  start_item(req);

  req.instr = 5'h11;
  req.op    = 2'b10;

  req.addr  = 7'h39;
  req.data  = 32'h00000004;

  finish_item(req);


  // SBDATA0

  req = jtag_txn::type_id::create("sbdata");

  start_item(req);

  req.instr = 5'h11;
  req.op    = 2'b10;

  req.addr  = 7'h3C;
  req.data  = 32'h00500093;

  finish_item(req);

   req = jtag_txn::type_id::create("sbaddr");

  start_item(req);

  req.instr = 5'h11;
  req.op    = 2'b10;

  req.addr  = 7'h39;
  req.data  = 32'h00000008;

  finish_item(req);


  // SBDATA0

  req = jtag_txn::type_id::create("sbdata");

  start_item(req);

  req.instr = 5'h11;
  req.op    = 2'b10;

  req.addr  = 7'h3C;
  req.data  = 32'h00500293;

  finish_item(req);

 /*  req = jtag_txn::type_id::create("sbaddr");

  start_item(req);

  req.instr = 5'h11;
  req.op    = 2'b10;

  req.addr  = 7'h39;
  req.data  = 32'h00000012;

  finish_item(req);


  // SBDATA0

  req = jtag_txn::type_id::create("sbdata");

  start_item(req);

  req.instr = 5'h11;
  req.op    = 2'b10;

  req.addr  = 7'h3C;
  req.data  = 32'h00501093;

  finish_item(req);
*/


endtask
endclass


class dmem_single_write_seq extends boot_base_seq;

  `uvm_object_utils(dmem_single_write_seq)

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("dmem_wr");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      // SBCS

       req.addr = 7'h38;

// SBADDRESS0

        req.addr = 7'h39;

    req.data = 32'h0001_1000;

// SBDATA0

    req.addr = 7'h3C;

    req.data = 32'h12733218;

    finish_item(req);

     start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      // SBCS

       req.addr = 7'h38;

// SBADDRESS0

        req.addr = 7'h39;

    req.data = 32'h0001_0000;

// SBDATA0

    req.addr = 7'h3C;

    req.data = 32'h10033218;

    finish_item(req);


  endtask

endclass


// CPU RESUME


class cpu_resume_seq extends boot_base_seq;

  `uvm_object_utils(cpu_resume_seq)

  function new(string name="cpu_resume_seq");
    super.new(name);
  endfunction

  task body();

    jtag_txn req;

    req = jtag_txn::type_id::create("resume_req");

    start_item(req);

      req.instr = 5'h11;
      req.op    = 2'b10;

      //  DMCONTROL ADDRESS
      req.addr  = 7'h10;

      //  RESUMEREQ VALUE
      req.data  = 32'h4000_0000;

    finish_item(req);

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



// DMEM SINGLE WRITE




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


// BOOT GO


class boot_go_seq extends boot_base_seq;

  `uvm_object_utils(boot_go_seq)

  task body();

    cpu_resume_seq resume_seq;

    resume_seq =cpu_resume_seq::type_id::create("resume_seq");

    resume_seq.start(m_sequencer);

  endtask

endclass



// FULL BOOT FLOW

class boot_flow_seq extends boot_base_seq;

  `uvm_object_utils(boot_flow_seq)

  task body();

    cpu_halt_seq            halt_seq;
    imem_single_write_seq imem_seq;
    dmem_single_write_seq dmem_seq;
    program_pc_zero_seq     pc_seq;
    boot_go_seq             go_seq;

    halt_seq =
      cpu_halt_seq::type_id::create("halt_seq");

    imem_seq =
      imem_single_write_seq::type_id::create("imem_seq");

    dmem_seq =
      dmem_single_write_seq::type_id::create("dmem_seq");

    pc_seq =
      program_pc_zero_seq::type_id::create("pc_seq");

    go_seq =
      boot_go_seq::type_id::create("go_seq");

    halt_seq.start(m_sequencer);

    imem_seq.start(m_sequencer);

    dmem_seq.start(m_sequencer);

    pc_seq.start(m_sequencer);

    go_seq.start(m_sequencer);

  endtask

endclass

`endif

