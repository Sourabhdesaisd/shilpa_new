/*
interface jtag_if();
 
  // JTAG
   logic tclk;
  logic trst_n;
  
  // EXTERNAL CLOCKS
  
  logic rc_clk;
  logic external_clk;
  logic pll_clk;

//       POWER ON RESET

  logic pll_lock_done;
  logic power_on_rst;

  // GPIO
  
 tri GPIO0;
    tri GPIO1;
    tri GPIO2;
    tri GPIO3;
    tri GPIO4;
    tri GPIO5;
    tri GPIO6;
    tri GPIO7;
    tri GPIO8;
    tri GPIO9;
    tri GPIO10;
    tri GPIO11;
    tri GPIO12;
    tri GPIO13;
    tri GPIO14;
  
  // DEBUG MODE
  
  logic tms;

  logic tdi;

  logic tdo;

// TB Drivers
    

    logic GPIO0_drv; GPIO0_oe;
    logic GPIO1_drv; GPIO1_oe;
    logic GPIO2_drv; GPIO2_oe;
    logic GPIO3_drv; GPIO3_oe;
    logic GPIO4_drv; GPIO4_oe;
    logic GPIO5_drv; GPIO5_oe;
    logic GPIO6_drv; GPIO6_oe;
    logic GPIO7_drv; GPIO7_oe;
    logic GPIO8_drv; GPIO8_oe;
    logic GPIO9_drv; GPIO9_oe;
    logic GPIO10_drv; GPIO10_oe;
    logic GPIO11_drv; GPIO11_oe;
    logic GPIO12_drv; GPIO12_oe;
    logic GPIO13_drv; GPIO13_oe;
    logic GPIO14_drv; GPIO14_oe;

    assign GPIO0  = GPIO0_oe  ? GPIO0_drv  : 1'bz;
    assign GPIO1  = GPIO1_oe  ? GPIO1_drv  : 1'bz;
    assign GPIO2  = GPIO2_oe  ? GPIO2_drv  : 1'bz;
    assign GPIO3  = GPIO3_oe  ? GPIO3_drv  : 1'bz;
    assign GPIO4  = GPIO4_oe  ? GPIO4_drv  : 1'bz;
    assign GPIO5  = GPIO5_oe  ? GPIO5_drv  : 1'bz;
    assign GPIO6  = GPIO6_oe  ? GPIO6_drv  : 1'bz;
    assign GPIO7  = GPIO7_oe  ? GPIO7_drv  : 1'bz;
    assign GPIO8  = GPIO8_oe  ? GPIO8_drv  : 1'bz;
    assign GPIO9  = GPIO9_oe  ? GPIO9_drv  : 1'bz;
    assign GPIO10 = GPIO10_oe ? GPIO10_drv : 1'bz;
    assign GPIO11 = GPIO11_oe ? GPIO11_drv : 1'bz;
    assign GPIO12 = GPIO12_oe ? GPIO12_drv : 1'bz;
    assign GPIO13 = GPIO13_oe ? GPIO13_drv : 1'bz;
    assign GPIO14 = GPIO14_oe ? GPIO14_drv : 1'bz;

 endinterface
*/


interface jtag_if();
 
  // JTAG
   logic tclk;
  logic trst_n;
  
  // EXTERNAL CLOCKS
  
  logic rc_clk;
  logic external_clk;
  logic pll_clk;

//       POWER ON RESET

  logic pll_lock_done;
  logic power_on_rst;

  // GPIO

//-----------------------------------------------------------------------

logic      [2:0]       ppl_config_reg_out              ;
logic      [31:0]      ds_adc_config0_reg_out          ;
logic      [15:0]      ds_adc_config1_reg_out          ;


logic      [17:0]      ds_adc_trim_reg_out             ;
logic      [2:0]       sar_adc_trim_reg_out            ;
logic      [11:0]      vtc_tdc_trim_reg_out            ;
logic      [2:0]       cs_dac_trim_reg_out             ;
logic      [2:0]       c_dac_trim_reg_out              ;
logic      [2:0]       opamp3v3_trim_reg_out           ;
logic      [2:0]       opampint_trim_reg_out           ;
logic      [2:0]       opamp2v5_trim_reg_out           ;


logic       [16:0]      gpio_pad_in                     ;


logic      [16:0]      gpio_pad_out                    ;
logic      [16:0]      gpio_pad_oe                     ;


logic      [31:0]      gpio_pullup_out                 ;
logic      [31:0]      gpio_pulldown_out               ;
logic      [31:0]      gpio_opendrain_out              ;
logic      [31:0]      gpio_scmitt_out                 ;
logic      [31:0]      gpio_drv0_out                   ;
logic      [31:0]      gpio_drv1_out                   ;
logic      [31:0]      gpio_int_en_out                 ;
logic      [31:0]      gpio_int_status_out             ;
logic      [31:0]      gpio_rise_en_out                ;
logic      [31:0]      gpio_fall_en_out                ;
logic      [31:0]      gpio_high_en_out                ;
logic      [31:0]      gpio_low_en_out                 ;
logic      [31:0]      gpio_lock_out                   ;
logic      [31:0]      gpio_sel_out                    ;



//-----------------------------------------------------------------------


  // DEBUG MODE
  
  logic tms;

  logic tdi;

  logic tdo;  

    
endinterface
