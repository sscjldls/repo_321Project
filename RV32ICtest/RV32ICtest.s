# Each instruction is annotated with:
#  -address
#  -encoding
#  -expanded 32-bit equivalent
#  -pc_inc value

# addr 0: addi x1, x0, 5          [32-bit RV32I]
# encoding: 0x00500093
# pc_inc = 4
    addi x1, x0, 5

# addr 4: c.addi x1, 1            [16-bit RVC]
# encoding: 0x0085
# expands to addi x1, x1, 1
# pc_inc = 2
    c.addi x1, 1

# addr 6: c.li x2, 3              [16-bit RVC]
# encoding: 0x410d
# expands to addi x2, x0, 3
# pc_inc = 2
    c.li x2, 3

# addr 8: lw x3, 0(x1)            [32-bit RV32I]
# encoding: 0x0000a183
# pc_inc = 4
    lw x3, 0(x1)

# addr 12: c.mv x4, x1            [16-bit RVC]
# encoding: 0x8206
# expands to add x4, x0, x1
# pc_inc = 2
    c.mv x4, x1

# addr 14: c.j +2                 [16-bit RVC]
# encoding: 0xa009
# expands to jal x0, 2
# pc_inc = 2
    c.j +2

# addr 16: c.slli x1, 1           [16-bit RVC, UNSUPPORTED]
# encoding: 0x0086
# not in supported subset, expands to NOP (addi x0, x0, 0)
# pc_inc = 2
    c.slli x1, 1

# addr 18: addi x0, x0, 0         [32-bit RV32I NOP]
# encoding: 0x00000013
# pc_inc = 4
    addi x0, x0, 0