`timescale 1ns/1ps

module archer_rv32ic_tb;
    reg         clk;
    reg         rst_n;
    wire [31:0] imem_out;

    archer_rv32ic dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .imem_out(imem_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // Expected expanded instructions in order
    // addr  0: addi x1, x0, 5       (32-bit) → 0x00500093  pc_inc=4
    // addr  4: c.addi x1, 1         (16-bit) → 0x00108093  pc_inc=2
    // addr  6: c.li x2, 3           (16-bit) → 0x00300113  pc_inc=2
    // addr  8: lw x3, 0(x1)         (32-bit) → 0x0000a183  pc_inc=4
    // addr 12: c.mv x4, x1          (16-bit) → 0x00100233  pc_inc=2
    // addr 14: c.j +2               (16-bit) → 0x0020006f  pc_inc=2
    // addr 16: c.slli          (unsupported) → 0x00000013  pc_inc=2
    // addr 18: addi x0, x0, 0       (32-bit) → 0x00000013  pc_inc=4
    // We track PC internally for display

    integer cycle;
    reg [31:0] expected [0:7];
    reg [31:0] pc_track;

    initial begin
        $dumpfile("archer_rv32ic_tb.vcd");
        $dumpvars(0, archer_rv32ic_tb);

        // load expected values
        expected[0] = 32'h00500093; // addi x1, x0, 5     (32-bit)
        expected[1] = 32'h00108093; // addi x1, x1, 1     (c.addi expanded)
        expected[2] = 32'h00300113; // addi x2, x0, 3     (c.li expanded)
        expected[3] = 32'h0000a183; // lw x3, 0(x1)       (32-bit)
        expected[4] = 32'h00100233; // add x4, x0, x1     (c.mv expanded)
        expected[5] = 32'h0020006f; // jal x0, 2          (c.j expanded)
        expected[6] = 32'h00000013; // NOP                (c.slli unsupported)
        expected[7] = 32'h00000013; // addi x0, x0, 0     (32-bit NOP)


        $display("Cycle | imem_out | Expected");

        // reset
        rst_n = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst_n = 1;
        #1;

        // runs for 8 cycles
        $display("  0   | %08h | %08h", imem_out, expected[0]);
        for (cycle = 1; cycle < 8; cycle = cycle + 1) begin
            @(posedge clk); #1;
            $display("  %0d   | %08h | %08h", cycle, imem_out, expected[cycle]);
        end

        $finish;
    end

endmodule