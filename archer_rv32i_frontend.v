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
// Archer RV32I single-cycle frontend wrapper (top-level entity)

`include "archerdefs.v"

module archer_rv32i_frontend (
         input clk,
	 input rst_n,
	 output [`XLEN-1:0] imem_out
        );
	
    // pc wires
    wire [`XLEN-1:0] pc_in;
    wire [`XLEN-1:0] pc_out;
    
    pc pc_inst (.clk(clk), 
                .rst_n(rst_n), 
                .datain(pc_in), 
                .dataout(pc_out));
    		   
    add4 add4_inst (.datain(pc_out), 
    		    .result(pc_in));
    		    
    rom imem (.addr(pc_out),
              .dataout(imem_out));
	
endmodule

