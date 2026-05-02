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
// Instruction Memory (program initialized ROM)

`include "archerdefs.v"

module testrom (
	input [`XLEN-1:0] addr,
	output [`XLEN-1:0] dataout
	);
	
  integer i;
  reg [7:0] rom_array [0:(2**(`ADDRLEN))-1];
  // changed to half to have 2 byte alignment
  wire [(`ADDRLEN-1):0] half_addr;
  
  assign half_addr = {addr[(`ADDRLEN-1):1], 1'b0};
  assign dataout = {rom_array[half_addr+3], rom_array[half_addr+2], rom_array[half_addr+1], rom_array[half_addr]};
  
  initial 
  begin

    // address 0, we have addi x1, x0, 5 (normal instruction)
    // 000000000101 00000 000 00001 0010011 = 32'h00500093
    rom_array[0] = 8'h93;
    rom_array[1] = 8'h00;
    rom_array[2] = 8'h50;
    rom_array[3] = 8'h00;
    
    // address 4, we have c.addi x1, 1 (compressed instruction)
    // 000 0 00001 00001 01 = 16'h0085
    rom_array[4] = 8'h85;
    rom_array[5] = 8'h00;

    // address 6, we have c.li x2, 3 (compressed instruction)
    // 010 0 00010 00011 01 = 16'h410d
    rom_array[6] = 8'h0d;
    rom_array[7] = 8'h41;
    
    // address 8, we have lw x3, 0(x1) (normal instruction)
    // 000000000000 00001 010 00011 0000011 = 32'h0000a183
    rom_array[8] = 8'h83;
    rom_array[9] = 8'ha1;
    rom_array[10] = 8'h00;
    rom_array[11] = 8'h00;
    
    // address 12, we have c.mv x4, x1 (compressed instruction)
    // 1000 00100 00001 10 = 16'h8206
    rom_array[12] = 8'h06;
    rom_array[13] = 8'h82;

    // address 14, we have c.j +2 (compressed instruction)
    // 2 = 0000 0000 0010
    // 101 00000000010 01 = 16'ha009
    rom_array[14] = 8'h09;
    rom_array[15] = 8'ha0;
    
    // address 16, we have c.slli x1, 1 (unsupported)
    // 000 0 00001 00001 10 = 16'h0086
    rom_array[16] = 8'h86;
    rom_array[17] = 8'h00;

    // address 18, we have addi x0, x0, 0 (normal NOP)
    // goes to 0x00000013
    rom_array[18] = 8'h13;
    rom_array[19] = 8'h00;
    rom_array[20] = 8'h00;
    rom_array[21] = 8'h00;

    // address 22, we have c.add x1, x2 (compressed isntruction)
    // 1001 00001 00010 10 = 16'h908a
    rom_array[22] = 8'h8a;
    rom_array[23] = 8'h90;

    // address 24, we have c.lw x8, 0(x8) (compressed isntruction)
    // 010 000 000 00 000 00 = 16'h4000
    rom_array[24] = 8'h00;
    rom_array[25] = 8'h40;

    // address 26, we have c.sw x8, x8, 0 (compressed isntruction)
    // 110 000 000 00 000 00 = 16'hc000
    rom_array[26] = 8'h00;
    rom_array[27] = 8'hc0;

    // address 28, we have c.beqz x8, +2 (compressed instruction)
    // 110 000 000 00010 01 = 16'hc009
    rom_array[28] = 8'h09;
    rom_array[29] = 8'hc0;
    
    // address 30, we have c.lwsp x1, 0(sp) (compressed instruction)
    // 010 0 00001 00000 10 = 16'h4082
    rom_array[30] = 8'h82;
    rom_array[31] = 8'h40;

    // address 32, we have c.swsp x1, 0(sp) (compressed instruction)
    // 110 000000 00001 10 = 16'hc006
    rom_array[32] = 8'h06;
    rom_array[33] = 8'hc0;

    // address 34, we have c.addi4spn x8, sp, 4 (compressed instruction)
    // 4 = 0000 0000 0100
    // 000 00000010 000 00 = 16'h0040
    rom_array[34] = 8'h40;
    rom_array[35] = 8'h00;
    
    for (i = 36; i < 2**(`ADDRLEN); i = i + 1) 
    begin
      rom_array[i] = 8'h00;
    end
    
  end
endmodule
