//
// SPDX-License-Identifier: CERN-OHL-P-2.0+
//
// Copyright (C) 2021-2026 Architectures for Intelligent Edge (ARCHIE) Lab, American University of Beirut
// Contributed by:
// Mazen A. R. Saghir <mazen@aub.edu.lb>
//
// This source is distributed WITHOUT ANY EXPRESS OR IMPLIED WARRANTY,
// INCLUDING OF MERCHANTABILITY, SATISFACTORY QUALITY AND FITNESS FOR
// A PARTICULAR PURPOSE. Please see the CERN-OHL-P v2 for applicable
// conditions.
//
// PC adder

`include "archerdefs.v"

module add4 (
		input [`XLEN-1:0] datain,
		input [2:0] pc_inc,
		output [`XLEN-1:0] result
	);
	
	// we are modifying the following code line to support a 2 or 4 bit increment not just 4
  	// assign result = datain + `XLEN'd4;
  	assign result = datain + {{29{1'b0}}, pc_inc};

endmodule
