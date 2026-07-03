# Directory: agents/jtag_agent/

## Description
This directory contains the complete UVM JTAG Agent used for verifying the JTAG interface and Debug Module Interface (DMI) functionality of the DUT.

The agent supports:
- JTAG TAP reset operation
- IR/DR shifting
- DMI read/write transactions
- IDCODE access
- BYPASS register verification

The agent is developed using standard UVM architecture with reusable components such as transaction, sequence, sequencer, driver, monitor, and BFM.

The BFM handles low-level JTAG pin driving through the interface.



## Contents

- "interface.sv"
  - JTAG interface containing DUT pins and debug clocks/resets.

- "jtag_txn.sv"
  - Transaction class containing:
    - instruction
    - operation type
    - address
    - write/read data

- "jtag_sequence.sv"
  - Generates JTAG transactions such as:
    - DMI write
    - DMI read
    - IDCODE read
    - BYPASS test

- "jtag_sequencer.sv"
  - Sends sequence items from sequence to driver.

- "jtag_driver.sv"
  - Receives transactions from sequencer.
  - Calls BFM tasks to drive JTAG protocol on DUT pins.


- "jtag_bfm.sv"
  - Bus Functional Model handling:
    - TCK generation
    - Debug clock generation
    - TAP FSM transitions
    - IR shifting
    - DR shifting
    - DMI access operations

- "jtag_agent.sv"
  - Top-level agent connecting:
    - sequencer
    - driver
    - monitor



Notes:-

1.TAP FSM transitions are controlled inside the BFM.
2.Driver operates at transaction level while BFM handles pin-level protocol.
3.Monitor can be connected to:
    scoreboard
    coverage collector
    protocol checker
4.Clock generation is handled internally by the BFM.
5.JTAG transactions are shifted LSB first.

