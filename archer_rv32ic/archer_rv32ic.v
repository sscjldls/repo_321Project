
`include "archerdefs.v"
 
module archer_rv32ic (
        input  clk,
        input  rst_n,
        output [`XLEN-1:0] imem_out
    );
 
    wire [`XLEN-1:0] pc_in;
    wire [`XLEN-1:0] pc_out;
    wire [`XLEN-1:0] raw_instr;
    wire [2:0] pc_inc;
 
    pc pc_inst (
        .clk (clk),
        .rst_n (rst_n),
        .datain (pc_in),
        .dataout (pc_out)
    );
 
    testrom imem (
        .addr (pc_out),
        .dataout (raw_instr)
    );
 
    idu idu_inst (
        .inst_word (raw_instr),
        .inst_exp (imem_out),
        .pc_inc (pc_inc)
    );
 
    add4 add4_inst (
        .datain(pc_out),
        .pc_inc(pc_inc),
        .result(pc_in)
    );

endmodule