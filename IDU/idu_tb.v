`timescale 1ns/1ps

module idu_tb;

    reg  [31:0] inst_word;
    wire [31:0] inst_exp;
    wire [2:0]  pc_inc;

    idu dut (
        .inst_word(inst_word),
        .inst_exp (inst_exp),
        .pc_inc   (pc_inc)
    );

    initial begin
        $dumpfile("idu_tb.vcd");
        $dumpvars(0, idu_tb);

        $display("Starting with 32 bit instructions: \n");

        // addi x1, x0, 5  →  32'h00500093
        // 000000000101 00000 000 00001 0010011
        inst_word = 32'h00500093;
        #10;
        $display("C.ADDI: inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // lw x2, 0(x1)  →  32'h00012103
        inst_word = 32'h00012103;
        // 000000000000 00001 010 00010 0000011
        #10;
        $display("C.LW: inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Yvan Testbenching: C.ADDI");

        // C.ADDI x1, 1
        // 000 0 00001 00001 01 = 16'h0085
        // expands to: addi x1, x1, 1
        inst_word = {16'h0000, 16'h0085};
        #10;
        $display("C.ADDI x1, 1 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.ADDI x2, -1
        // 000 1 00010 11111 01 = 16'h117d
        // expands to: addi x2, x2, -1
        inst_word = {16'h0000, 16'h117d};
        #10;
        $display("C.ADDI x2, -1 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.NOP (rd=0, imm=0) addi x0, x0, 0 = NOP
        // inst = 000 0 00000 00000 01 = 16'h0001
        inst_word = {16'h0000, 16'h0001};
        #10;
        $display("C.NOP goes to NOP inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Yvan Testbenching: C.LW");

        // C.LW x8, 0(x8)
        // 010 000 000 00 000 00 = 16'h4000
        // expands to: lw x8, 0(x8)
        // 000000000000 01000 010 01000 0000011
        inst_word = {16'h0000, 16'h4000};
        #10;
        $display("C.LW x8, 0(x8) inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.LW x9, 4(x8)
        // 4 = 0000 0000 0100
        // 010 000 000 10 001 00 = 16'h4044
        // expands to: lw x9, 4(x8)
        
        inst_word = {16'h0000, 16'h4044};
        #10;
        $display("C.LW x9, 4(x8) inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Yvan Testbenching: C.BEQZ");

        // C.BEQZ x8, +2
        // 2 = 0000 0000 0010
        // 110 000 000 00010 01 = 16'hc009
        // expands to: beq x8, x0, 2
        inst_word = {16'h0000, 16'hc009};
        #10;
        $display("C.BEQZ x8, +2 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.BEQZ x9, -2
        // -2 = 1111 1111 1110
        // 110 1 11 00 1 111 11 01 = 16'hdcfd
        // expands to: beq x9, x0, -2
        inst_word = {16'h0000, 16'hdcfd};
        #10;
        $display("C.BEQZ x9, -2 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);


        $display("\n Rayen Testbenching: C.LI");
        // C.LI x1, 1
        // 010 0 00001 00001 01 = 16'h4085
        // expands to: addi x1, x0, 1
        inst_word = {16'h0000, 16'h4085};
        #10;
        $display("C.LI x1, +1 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.LI x3, -4
        // 010 1 00011 11100 01 = 16'h51f1
        // expands to: addi x3, x0, -4
        inst_word = {16'h0000, 16'h51f1};
        #10;
        $display("C.LI x3, -4 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Rayen Testbenching: C.SW");

        // C.SW x8, x8, 0
        // 110 000 000 00 000 00 = 16'hc000
        // expands to: sw x8, 0(x8)
        inst_word = {16'h0000, 16'hc000};
        #10;
        $display("C.SW x8, 0(x8) inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.SW x8, x9, 4
        // 4 = 0000 0000 0100
        // 110 000 000 10 001 00 = 16'hc044
        // expands to: sw x9, 4(x8)
        inst_word = {16'h0000, 16'hc044};
        #10;
        $display("C.SW x9, 4(x8) inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Rayen Testbenching: C.J");

        // C.J +2
        // 2 = 000 0000 0010 
        // 101 00000000010 01 = 16'ha009
        // expands to: jal x0, 2
        inst_word = {16'h0000, 16'ha009};
        #10;
        $display("C.J +2 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.J -2
        // -2 = 111 1111 1110 
        // 101 11111111110 01 = 16'hbffd
        // expands to: jal x0, -2
        inst_word = {16'h0000, 16'hbffd};
        #10;
        $display("C.J -2 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);


        $display("\n Saad Testbenching: C.MV");

        // C.MV x1, x2
        // 1000 0000 1 000 10 10 = 16'h808a
        // expands to: add x1, x0, x2
        inst_word = {16'h0000, 16'h808a};
        #10;
        $display("C.MV x1, x2 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.MV x3, x4
        // 1000 00011 00100 10 = 16'h8192
        // expands to: add x3, x0, x4
        inst_word = {16'h0000, 16'h8192};
        #10;
        $display("C.MV x3, x4 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Saad Testbenching: C.ADD");

        // C.ADD x1, x2
        // 1001 00001 00010 10 = 16'h908a
        // expands to: add x1, x1, x2
        inst_word = {16'h0000, 16'h908a};
        #10;
        $display("C.ADD x1, x2 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Saad Testbenching: C.LWSP");

        // C.LWSP x1, 0(x2)
        // 010 0 00001 00000 10 = 16'h4082
        // expands to: lw x1, 0(x2)
        inst_word = {16'h0000, 16'h4082};
        #10;
        $display("C.LWSP x1, 0(sp) inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.LWSP x1, 4(x2)  offset=4
        // 4 = 0000 0000 0100
        // 010 0 00001 00100 10 = 16'h4092
        // expands to: lw x1, 4(x2)
        inst_word = {16'h0000, 16'h4092};
        #10;
        $display("C.LWSP x1, 4(sp) inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.LWSP when rd = 0
        // 010 0 00000 00000 10 = 16'h4002
        inst_word = {16'h0000, 16'h4002};
        #10;
        $display("C.LWSP rd=0 (reserved) goes to NOP inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Saad Testbenching: C.SWSP");

        // C.SWSP x1, 0(x2)  offset=0
        // 110 000000 00001 10 = 16'hc006
        // expands to: sw x1, 0(x2)
        inst_word = {16'h0000, 16'hc006};
        #10;
        $display("C.SWSP x1, 0(sp) inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Saad Testbenching: C.ADDI4SPN");

        // C.ADDI4SPN x8, 4
        // 4 = 0000 0000 0100
        // 000 00000010 000 00 = 16'h0040
        // expands to: addi x8, x2, 4
        inst_word = {16'h0000, 16'h0040};
        #10;
        $display("C.ADDI4SPN x8, sp, 4 inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.ADDI4SPN reserved (nzuimm=0) goes to NOP
        // 000 00000000 000 00 = 16'h0000
        inst_word = {16'h0000, 16'h0000};
        #10;
        $display("C.ADDI4SPN nzuimm=0 (reserved) goes to NOP inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        

        $display("\n Unsupported RVC go to NOP");

        // C.SLLI x1, 1
        // 000 0 00001 00001 10 = 16'h0086
        // slli x1, x1, 1
        inst_word = {16'h0000, 16'h0086};
        #10;
        $display("C.SLLI (unsupported) goes to NOP inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        // C.AND x8, x9
        // 100011 000 11 001 01 = 16'h8c65
        // and x8, x8, x9
        inst_word = {16'h0000, 16'h8c65};
        #10;
        $display("Unsupported RVC goes to NOP inst_exp=%08h, pc_inc=%03b", inst_exp, pc_inc);

        $display("\n Mixed Sequence pc_inc check");

        inst_word = {16'h0000, 16'h0085}; // C.ADDI (compressed)
        #10;
        if (pc_inc === 3'b010)
            $display("PASS | Mixed: compressed has pc_inc=2");
        else
            $display("FAIL | Mixed: compressed has pc_inc=%03b (expected 010)", pc_inc);

        inst_word = 32'h00500093; // addi x1,x0,5 (32-bit)
        #10;
        if (pc_inc === 3'b100)
            $display("PASS | Mixed: 32-bit has pc_inc=4");
        else
            $display("FAIL | Mixed: 32-bit has pc_inc=%03b (expected 100)", pc_inc);
    end

endmodule
