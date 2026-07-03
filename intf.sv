`timescale 1ns/1ps
interface debug_if;

logic tck;
logic tms;
logic tdi;
logic trst_n;
logic tdo;
logic [40:0] dmi_pkt_dbg;

// JTAG signals

logic dbg_clk;
logic dbg_resetn;

// Debug domain

logic PCLK;
logic PRESETn;

// APB domain

logic pb_insn_valid;
logic [31:0] pb_insn;
logic hart_running;
logic hart_halted;
logic hart_reset;

// DUT outputs

endinterface
