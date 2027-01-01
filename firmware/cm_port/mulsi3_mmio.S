.section .text
.globl __mulsi3
.type __mulsi3, @function
__mulsi3:
    lui a5, 0x10000
    sw a0, 32(a5)
    sw a1, 36(a5)
    nop
    nop
    lw a0, 40(a5)
    ret
.size __mulsi3, .-__mulsi3
