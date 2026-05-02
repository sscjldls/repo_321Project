
`include "archerdefs.v"


module idu(
        input [31:0] inst_word, 
        output reg [31:0] inst_exp, 
        output reg [2:0] pc_inc
    );

    wire [15:0] input_low = inst_word[15:0];
    wire is_32bit = (input_low[1:0] == 2'b11);

    // C.MV: add rd, x0, rs2
    wire [4:0]  cmv_rd  = input_low[11:7];
    wire [4:0]  cmv_rs2 = input_low[6:2];
    wire [31:0] cmv_exp = {
                    7'b0000000,
                    cmv_rs2,
                    5'b00000,
                    3'b000,
                    cmv_rd,
                    `OPCODE_RTYPE
                };


    // C.ADD: add rd, rd, rs2
    wire [4:0]  cadd_rd  = input_low[11:7];
    wire [4:0]  cadd_rs2 = input_low[6:2];
    wire [31:0] cadd_exp = {
                    7'b0000000,
                    cadd_rs2,
                    cadd_rd,
                    3'b000,
                    cadd_rd,
                    `OPCODE_RTYPE
                };


    // C.LWSP: lw rd, offset(x2)
    wire [4:0]  clwsp_rd  = input_low[11:7];
    wire [7:0]  clwsp_off = {input_low[3:2], input_low[12], input_low[6:4], 2'b00};
    wire [31:0] clwsp_exp = {
                    {4'b0000, clwsp_off},
                    5'b00010,
                    3'b010,
                    clwsp_rd,
                    `OPCODE_LOAD
                };


    // C.SWSP: sw rs2, offset(x2)
    wire [4:0]  cswsp_rs2 = input_low[6:2];
    wire [7:0]  cswsp_off = {input_low[8:7], input_low[12:9], 2'b00};
    wire [31:0] cswsp_exp = {
                    {4'b0000, cswsp_off[7:5]},
                    cswsp_rs2,
                    5'b00010,
                    3'b010,
                    cswsp_off[4:0],
                    `OPCODE_STORE
                };


    // C.ADDI4SPN: addi rd', x2, nzuimm
    wire [4:0]  caddi4spn_rd  = {2'b01, input_low[4:2]};
    wire [9:0]  caddi4spn_imm = {input_low[10:7], input_low[12:11], input_low[5], input_low[6], 2'b00};
    wire [31:0] caddi4spn_exp = {
                    {2'b00, caddi4spn_imm},
                    5'b00010,
                    3'b000,
                    caddi4spn_rd,
                    `OPCODE_IMM
                };

    // C.J wire stuff for Rayen
    wire [11:1] cj_off;
    assign cj_off[11] = input_low[12];
    assign cj_off[10] = input_low[8];
    assign cj_off[9:8] = input_low[10:9];
    assign cj_off[7] = input_low[6];
    assign cj_off[6] = input_low[7];
    assign cj_off[5] = input_low[2];
    assign cj_off[4] = input_low[11];
    assign cj_off[3:1] = input_low[5:3];

    always@(*)
        begin
        if(is_32bit)
            begin
            inst_exp = inst_word;
            pc_inc = 3'b100;
            end
        else
            begin
            pc_inc = 3'b010;
            casez ({input_low[15:13], input_low[1:0]})
                // C.ADDI - Yvan
                5'b000_01: inst_exp = {
                    {{6{input_low[12]}}, input_low[12], input_low[6:2]},
                    input_low[11:7],
                    3'b000,
                    input_low[11:7],
                    `OPCODE_IMM
                };

                // C.LI - Rayen
                5'b010_01: inst_exp = {
                    {{7{input_low[12]}}, input_low[6:2]},
                    5'b00000,             // rs1 = x0
                    3'b000,               // funct3
                    input_low[11:7],      // rd
                    `OPCODE_IMM           // 0010011
				};

                // C.LW - Yvan
                5'b010_00: inst_exp = {
                    5'b00000, input_low[5], input_low[12:10], input_low[6], 2'b00,
                    2'b01, input_low[9:7],
                    3'b010,
                    2'b01, input_low[4:2],
                    `OPCODE_LOAD
                };

                // C.SW - Rayen
                5'b110_00: inst_exp = {
                    5'b00000,                    // imm[11:7] = 0
                    input_low[5],                // imm[6]  = uimm[6]
                    input_low[12],               // imm[5]  = uimm[5]
                    {2'b01, input_low[4:2]},     // rs2 = rs2' (reg offset +8)
                    {2'b01, input_low[9:7]},     // rs1 = rs1' (reg offset +8)
                    3'b010,                      // funct3 = word
                    input_low[11:10],            // imm[4:3] = uimm[4:3]
                    input_low[6],                // imm[2]   = uimm[2]
                    2'b00,                       // imm[1:0] = 0 (word-aligned)
                    `OPCODE_STORE
                };


                // C.J - Rayen
                5'b101_01: inst_exp = {
                    cj_off[11],        // imm[20] = sign bit = offset[11]
                    cj_off[10:1],      // imm[10:1]
                    cj_off[11],        // imm[11]
                    {8{cj_off[11]}},   // imm[19:12] sign-extended
                    5'b00000,          // rd = x0
                    `OPCODE_JAL
                };


                // C.BEQZ - Yvan
                5'b110_01: inst_exp = {
                    input_low[12],
                    input_low[12], input_low[12], input_low[12],
                    input_low[6], input_low[5], input_low[2],
                    5'b00000, //rs2 = x0
                    2'b01, input_low[9:7], //rs1
                    3'b000, //funct3
                    input_low[11], input_low[10], input_low[4], input_low[3],
                    input_low[12],
                    `OPCODE_BRANCH
                };

                // C.ADDI4SPN - Saad
                5'b000_00: begin
                    if (input_low[12:5] == 8'b0)
                        inst_exp = 32'h00000013;
                    else
                        inst_exp = caddi4spn_exp;
                end


                // C.MV / C.ADD / C.LWSP / C.SWSP - Saad
                5'b100_10: begin
                    if (input_low[12] == 1'b0 && input_low[6:2] != 5'b0)
                        inst_exp = cmv_exp;
                    else if (input_low[12] == 1'b1 && input_low[6:2] != 5'b0 && input_low[11:7] != 5'b0)
                        inst_exp = cadd_exp;
                    else
                        inst_exp = 32'h00000013;
                end

                // C.LWSP - Saad
                5'b010_10: begin
                    if (input_low[11:7] == 5'b0)
                        inst_exp = 32'h00000013;
                    else
                        inst_exp = clwsp_exp;
                end
 
                // C.SWSP - Saad
                5'b110_10: inst_exp = cswsp_exp;

                // default: unsupported RVC → NOP
                default: inst_exp = 32'h00000013;
            endcase
        end
    end  
endmodule