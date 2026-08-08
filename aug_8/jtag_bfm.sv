
class jtag_bfm;

  virtual jtag_if vif;

  function new(virtual jtag_if vif);
    this.vif = vif;
  endfunction
  
  
   task run_clock();
    vif.tclk = 1'b0;
    forever begin
      #5 vif.tclk = 1'b1;
      #5 vif.tclk = 1'b0;
    end
  endtask

  // RESET
  
task reset_tap();
    vif.trst_n = 0;
    repeat (5) @(posedge vif.tclk);
    vif.trst_n = 1;
  endtask


  //dbg

// task run_dbg_clock();///
//    vif.tclk = 1'b0;
//    forever begin
//      #10 vif.tclk = 1'b1;
//      #10 vif.tclk = 1'b0;
//    end
//  endtask/////


task apply_resets();

  // INITIALIZE
  vif.tms        = 1'b1;
  vif.tdi        = 1'b0;
  
  vif.trst_n     = 1'b0;
//  vif.dbg_resetn = 1'b0;
 
 repeat (5) @(posedge vif.tclk);
 @(negedge vif.tclk);
    vif.trst_n     = 1'b1;
   // vif.dbg_resetn = 1'b1;
    //vif.PRESETn    = 1'b1;

endtask


 task drive_tms(input bit val);
    @(negedge vif.tclk);   // drive on falling edge
    vif.tms = val;
    @(posedge vif.tclk);   // TAP samples on rising edge 
  endtask
  

task tap_reset();

    repeat(6)
      drive_tms(1'b1);

    drive_tms(1'b0);
  endtask


  task goto_idle();
       drive_tms(0);
  endtask

  //``````````````````````````SHIFT IR PATH``````````````````````````````````````````````````//
  
   task goto_shift_ir();
    drive_tms(1'b1);   //            Select-DR-Scan
    drive_tms(1'b1);   // Sel-DR-Scan  -> Select-IR-Scan
    drive_tms(1'b0);   // Sel-IR-Scan  -> Capture-IR
    drive_tms(1'b0);   // Capture-IR   -> Shift-IR
  endtask

  
  //`````````````````````````````````````````SHIFT DR PATH`````````````````````````````````// 
 task goto_shift_dr();
    drive_tms(1'b1);   // RTI         -> Select-DR-Scan
    drive_tms(1'b0);   // Sel-DR-Scan -> Capture-DR
    drive_tms(1'b0);   // Capture-DR  -> Shift-DR
  endtask


  //````````````````````````````````````````````SHIFT IR```````````````````````````````//
  
task shift_ir(
    input  bit [4:0] instr,
    output bit [4:0] ir_resp
);

for (int i = 0; i < 5; i++) begin

    @(negedge vif.tclk);

    vif.tdi = instr[i];
    vif.tms = (i == 4) ? 1'b1 : 1'b0;

    @(posedge vif.tclk);

    ir_resp[i] = vif.tdo;

end

drive_tms(1); // UPDATE_IR
drive_tms(0); // IDLE

$display("BFM SHIFT IR = %0h", instr);

endtask

  //`````````````````````````````````````SHIFT DR``````````````````````````````// 
  
  task shift_dr(input bit [31:0] din,
              output bit [31:0] dout);

   
  for (int i = 0; i < 32; i++) begin

    @(negedge vif.tclk);
  vif.tdi = din[i];
  vif.tms = (i == 31) ? 1'b1 : 1'b0;

  @(posedge vif.tclk);        
  dout[i] = vif.tdo;
    end

  drive_tms(1);
  drive_tms(0);

endtask

//`````````````````````````````````````````shift_dr_41`````````````````````````````````//

task shift_dr_41(input bit [40:0] din,
                 output bit [40:0] dout);
   
  for (int i = 0; i < 41; i++) begin
@(negedge vif.tclk);
  vif.tdi = din[i];
  vif.tms = (i == 40) ? 1'b1 : 1'b0;;

  @(posedge vif.tclk);      
  dout[i] = vif.tdo;
  end

  drive_tms(1);
  drive_tms(0);
  $display("dr_in = %h", din);
endtask

//```````````````````````````````````DMI_WRITE```````````````````````````````````//

  task dmi_write
  (
      input bit [6:0]  addr,
      input bit [31:0] data
  );

    bit [40:0] dr_in;
    bit [40:0] dr_out;

    bit [4:0]  ir_resp;

    // {ADDR, DATA, OP}
    dr_in = {addr, data, 2'b10};
   
    // SELECT DMI ACCESS REGISTER
//    goto_shift_ir();//////
//    shift_ir(5'h11, ir_resp);//////////

    // SHIFT DMI PACKET
    goto_shift_dr();
    shift_dr_41(dr_in, dr_out);
repeat(5)
@(posedge vif.tclk);
    $display("[JTAG_BFM] DMI_WRITE ADDR=%h DATA=%h", addr, data);

  endtask
  // ------------------------------------------------------------
// DMI NOP
// ------------------------------------------------------------
task dmi_nop();

    bit [40:0] dr_in;
    bit [40:0] dr_out;

    // {ADDR, DATA, OP}
    dr_in = {7'h00,32'h0000_0000,2'b00};

    goto_shift_dr();
    shift_dr_41(dr_in,dr_out);

    repeat(5)
      @(posedge vif.tclk);

    $display("[JTAG_BFM] DMI NOP");

endtask

//`````````````````````````````````````DMI_READ```````````````````````````````//
/*  task dmi_read (
      input  bit [6:0]  addr,
      output bit [31:0] rdata    );

    bit [40:0] dr_in;
    bit [40:0] dr_out;
    bit [4:0]  ir_resp;

    // READ COMMAND
    dr_in = {addr, 32'h0, 2'b01};
$display("dr_in = %h", dr_in);
    // SELECT DMI REGISTER
//    goto_shift_ir();////////
//    shift_ir(5'h11, ir_resp);/////////////

    // SEND READ REQUEST
    goto_shift_dr();
    shift_dr_41(dr_in, dr_out);
repeat(5)
      @(posedge vif.tclk);

        rdata = dr_out[33:2];

    $display("[JTAG_BFM] DMI_READ ADDR=%h DATA=%h",
              addr, rdata);

  endtask
*/
task dmi_read (
    input  bit [6:0]  addr,
    output bit [31:0] rdata
);

    bit [40:0] dr_in;
    bit [40:0] dr_out;
    bit [40:0] dr_dummy;
    bit [4:0]  ir_resp;

    // First scan : Send Read Request
    dr_in = {addr,32'h0,2'b01};

    goto_shift_ir();
    shift_ir(5'h11, ir_resp);

    goto_shift_dr();
    shift_dr_41(dr_in, dr_out);

    // Give the Debug Module time to prepare the response
    repeat(5) @(posedge vif.tclk);

    // Second scan : Capture previous response
    dr_dummy = {7'h0,32'h0,2'b00};   // NOP

    goto_shift_dr();
    shift_dr_41(dr_dummy, dr_out);

    rdata = dr_out[33:2];

    $display("[JTAG_BFM] DMI_READ ADDR=%h DATA=%h", addr, rdata);

endtask

//```````````````````````````````````````BYPASS_TEST`````````````````````````````//
 task bypass_test();

  bit [4:0] ir_resp;
  bit bypass_in;
  bit bypass_out;

  bypass_in = 1'b1;

  // LOAD BYPASS INSTRUCTION
 
  goto_shift_ir();
  shift_ir(5'h1F, ir_resp);

  // SHIFT BYPASS REGISTER
  
  goto_shift_dr();

  @(negedge vif.tclk);

  vif.tdi = bypass_in;
  vif.tms = 1'b0;

  @(posedge vif.tclk);

 @(negedge vif.tclk);

  vif.tdi = 1'b0;
  vif.tms = 1'b1;
@(posedge vif.tclk);
  

  bypass_out = vif.tdo;

  drive_tms(1);
  drive_tms(0);

  $display("[JTAG_BFM] BYPASS IN=%0b OUT=%0b",bypass_in, bypass_out);

endtask


//`````````````````````````````````````READ_IDCODE``````````````````````````//

  task read_idcode(output bit [31:0] idcode);

    bit [31:0] dr_out;
    bit [31:0] dr_in;
    bit [4:0]  ir_resp;

    goto_shift_ir();
    shift_ir(5'h01, ir_resp);

    goto_shift_dr();
    shift_dr(32'h0, dr_out);

    idcode = dr_out;

    $display("[JTAG_BFM] IDCODE = %h", idcode);

  endtask
 endclass
 


/*
class jtag_bfm;

  virtual jtag_if vif;

  function new(virtual jtag_if vif);
    this.vif = vif;
  endfunction
  
  
   task run_clock();
    vif.tclk = 1'b0;
    forever begin
      #5 vif.tclk = 1'b1;
      #5 vif.tclk = 1'b0;
    end
  endtask

  // RESET
  
task reset_tap();
    vif.trst_n = 0;
    repeat (5) @(posedge vif.tclk);
    vif.trst_n = 1;
  endtask


  //dbg

 task run_dbg_clock();
    vif.dbg_clk = 1'b0;
    forever begin
      #10 vif.dbg_clk = 1'b1;
      #10 vif.dbg_clk = 1'b0;
    end
  endtask

task run_pclk();
    vif.pclk = 1'b0;
    forever begin
      #10 vif.pclk = 1'b1;
      #10 vif.pclk = 1'b0;
    end
  endtask

task apply_resets();

  // INITIALIZE
  vif.tms        = 1'b1;
  vif.tdi        = 1'b0;
  
  vif.trst_n     = 1'b0;
  vif.dbg_resetn = 1'b0;
  //vif.PRESETn    = 1'b0;

  repeat (5) @(posedge vif.tclk);
 @(negedge vif.tclk);
    vif.trst_n     = 1'b1;
    vif.dbg_resetn = 1'b1;
    //vif.PRESETn    = 1'b1;

endtask


 task drive_tms(input bit val);
    @(negedge vif.tclk);   // drive on falling edge
    vif.tms = val;
    @(posedge vif.tclk);   // TAP samples on rising edge 
  endtask
  

task tap_reset();

    repeat(6)
      drive_tms(1'b1);

    drive_tms(1'b0);
  endtask


  task goto_idle();
       drive_tms(0);
  endtask

  //``````````````````````````SHIFT IR PATH``````````````````````````````````````````````````//
  
   task goto_shift_ir();
    drive_tms(1'b1);   //            Select-DR-Scan
    drive_tms(1'b1);   // Sel-DR-Scan  -> Select-IR-Scan
    drive_tms(1'b0);   // Sel-IR-Scan  -> Capture-IR
    drive_tms(1'b0);   // Capture-IR   -> Shift-IR
  endtask

  
  //`````````````````````````````````````````SHIFT DR PATH`````````````````````````````````// 
 task goto_shift_dr();
    drive_tms(1'b1);   // RTI         -> Select-DR-Scan
    drive_tms(1'b0);   // Sel-DR-Scan -> Capture-DR
    drive_tms(1'b0);   // Capture-DR  -> Shift-DR
  endtask


  //````````````````````````````````````````````SHIFT IR```````````````````````````````//
  
task shift_ir(
    input  bit [4:0] instr,
    output bit [4:0] ir_resp
);

for (int i = 0; i < 5; i++) begin

    @(negedge vif.tclk);

    vif.tdi = instr[i];
    vif.tms = (i == 4) ? 1'b1 : 1'b0;

    @(posedge vif.tclk);

    ir_resp[i] = vif.tdo;

end

drive_tms(1); // UPDATE_IR
drive_tms(0); // IDLE

$display("BFM SHIFT IR = %0h", instr);

endtask

  //`````````````````````````````````````SHIFT DR``````````````````````````````// 
  
  task shift_dr(input bit [31:0] din,
              output bit [31:0] dout);

   
  for (int i = 0; i < 32; i++) begin

    @(negedge vif.tclk);
  vif.tdi = din[i];
  vif.tms = (i == 31) ? 1'b1 : 1'b0;

  @(posedge vif.tclk);        
  dout[i] = vif.tdo;
    end

  drive_tms(1);
  drive_tms(0);

endtask

//`````````````````````````````````````````shift_dr_41`````````````````````````````````//

task shift_dr_41(input bit [40:0] din,
                 output bit [40:0] dout);
   
  for (int i = 0; i < 41; i++) begin
@(negedge vif.tclk);
  vif.tdi = din[i];
  vif.tms = (i == 40) ? 1'b1 : 1'b0;;

  @(posedge vif.tclk);      
  dout[i] = vif.tdo;
  end

  drive_tms(1);
  drive_tms(0);
  $display("dr_in = %h", din);
endtask

//```````````````````````````````````DMI_WRITE```````````````````````````````````//

  task dmi_write
  (
      input bit [6:0]  addr,
      input bit [31:0] data
  );

    bit [40:0] dr_in;
    bit [40:0] dr_out;

    bit [4:0]  ir_resp;

    // {ADDR, DATA, OP}
    dr_in = {addr, data, 2'b10};
    $display("dr_in = %h", dr_in);
    // SELECT DMI ACCESS REGISTER
    goto_shift_ir();
    shift_ir(5'h11, ir_resp);

    // SHIFT DMI PACKET
    goto_shift_dr();
    shift_dr_41(dr_in, dr_out);
repeat(20)
@(posedge vif.dbg_clk);
    $display("[JTAG_BFM] DMI_WRITE ADDR=%h DATA=%h", addr, data);

  endtask

//`````````````````````````````````````DMI_READ```````````````````````````````//
  task dmi_read (
      input  bit [6:0]  addr,
      output bit [31:0] rdata    );

    bit [40:0] dr_in;
    bit [40:0] dr_out;
    bit [4:0]  ir_resp;

    // READ COMMAND
    dr_in = {addr, 32'h0, 2'b01};
$display("dr_in = %h", dr_in);
    // SELECT DMI REGISTER
    goto_shift_ir();
    shift_ir(5'h11, ir_resp);

    // SEND READ REQUEST
    goto_shift_dr();
    shift_dr_41(dr_in, dr_out);

        rdata = dr_out[33:2];

    $display("[JTAG_BFM] DMI_READ ADDR=%h DATA=%h",
              addr, rdata);

  endtask


//```````````````````````````````````````BYPASS_TEST`````````````````````````````//
 task bypass_test();

  bit [4:0] ir_resp;
  bit bypass_in;
  bit bypass_out;

  bypass_in = 1'b1;

  // LOAD BYPASS INSTRUCTION
 
  goto_shift_ir();
  shift_ir(5'h1F, ir_resp);

  // SHIFT BYPASS REGISTER
  
  goto_shift_dr();

  @(negedge vif.tclk);

  vif.tdi = bypass_in;
  vif.tms = 1'b0;

  @(posedge vif.tclk);

 @(negedge vif.tclk);

  vif.tdi = 1'b0;
  vif.tms = 1'b1;
@(posedge vif.tclk);
  

  bypass_out = vif.tdo;

  drive_tms(1);
  drive_tms(0);

  $display("[JTAG_BFM] BYPASS IN=%0b OUT=%0b",bypass_in, bypass_out);

endtask


//`````````````````````````````````````READ_IDCODE``````````````````````````//

  task read_idcode(output bit [31:0] idcode);

    bit [31:0] dr_out;
    bit [31:0] dr_in;
    bit [4:0]  ir_resp;

    goto_shift_ir();
    shift_ir(5'h01, ir_resp);

    goto_shift_dr();
    shift_dr(32'h0, dr_out);

    idcode = dr_out;

    $display("[JTAG_BFM] IDCODE = %h", idcode);

  endtask
 endclass
*/
