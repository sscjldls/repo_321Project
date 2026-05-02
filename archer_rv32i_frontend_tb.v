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
// Archer datapath test bench

//`include "archerdefs.v"
`timescale 1ns / 1ns

module archer_rv321_frontend_tb;

    integer i;

    reg tb_clk = 1'b0;
    reg tb_rst_n = 1'b1;

    wire [`XLEN-1:0] tb_imem_dataout;
    
    archer_rv32i_frontend archer (.clk(tb_clk),
    				  .rst_n(tb_rst_n),
    				  .imem_out(tb_imem_dataout));


     initial
     begin
       #7; tb_rst_n = 1'b0;
       #6; tb_rst_n = 1'b1;
     end
     
     initial
     begin
       for (i = 1; i < 512; i = i + 1)
       begin
         #10;
         tb_clk = ~tb_clk;
       end
     end

endmodule



