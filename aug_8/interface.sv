/*interface jtag_if();

  //-----------------------------------
  // System clocks and reset
  //-----------------------------------

  logic clk;

  logic pclk;

  logic rst;

  logic tclk;

  logic trst_n;
 logic dbg_resetn;
 logic dbg_clk;
logic boot_load_enable;
  
  // JTAG pins
  
  logic tms;

  logic tdi;

  logic tdo;

// UART
  //-----------------------

  logic UART_rx;

  logic UART_tx;


  //-----------------------
  // SPI
  //-----------------------

  logic SPI_MISO;

  logic SPI_MOSI;

  logic SPI_sclk;

  logic SPI_ss;

   
   // I2C
 

  tri   I2C_sda;

  logic I2C_scl;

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

//          POWER ON RESET

  logic pll_lock_done;
  logic power_on_rst;

  
  // GPIO
  
  logic gpio_9_external_en;
  logic gpio_10_pin_in;
  logic gpio_11_pin_in;

   logic UART_rx;
  logic UART_tx;

 
  logic SPI_MISO;
  logic SPI_MOSI;
  logic SPI_sclk;
  logic SPI_ss;

  
 // tri I2C_sda;
  logic I2C_scl;

  // DEBUG MODE
  
  logic tms;

  logic tdi;

  logic tdo;



   //logic dbg_resetn;
   //logic dbg_clk;

endinterface
