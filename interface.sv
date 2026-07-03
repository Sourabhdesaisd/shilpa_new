interface jtag_if();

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
