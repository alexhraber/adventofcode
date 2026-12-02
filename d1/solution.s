.macro offer v, w
    cmp w9, \w
    b.ls 9f
    dup v2.4s, \w
    cmeq v2.4s, \v\().4s, v2.4s
    dup v3.4s, w9
    bit \v\().16b, v3.16b, v2.16b
    uminv s2, \v\().4s
    fmov \w, s2
9:
.endm

.macro product v, w
    umov w13, \v\().s[0]
    umov w14, \v\().s[1]
    umov w15, \v\().s[2]
    and w13, w13, #1023
    and w14, w14, #1023
    and w15, w15, #1023
    mul w13, w13, w14
    mul \w, w13, w15
.endm

.text
.globl _main
.p2align 2
_main:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    cmp w0,#2
    b.ne fail
    ldr x0,[x1,#8]
    mov w1,#0
    bl _open
    tbnz w0,#31,fail
    mov w19,w0
    mov x1,#0
    mov w2,#2
    bl _lseek
    cmp x0,#0
    b.le fail
    tst x0,#3
    b.ne fail
    mov x20,x0
    mov x1,x0
    mov x0,#0
    mov w2,#1
    mov w3,#2
    mov w4,w19
    mov x5,#0
    bl _mmap
    cmn x0,#1
    b.eq fail
    mov x10,x0
    add x11,x0,x20
    adrp x20,counts@PAGE
    add x20,x20,counts@PAGEOFF
    mov w12,#10
parse:
    ldr w8,[x10],#4
    and w9,w8,#15
    ubfx w13,w8,#8,#4
    ubfx w14,w8,#16,#4
    madd w9,w9,w12,w13
    madd w9,w9,w12,w14
    cmp w9,#1000
    b.hs fail
    ldr w13,[x20,x9,lsl #2]
    add w13,w13,#1
    str w13,[x20,x9,lsl #2]
    cmp x10,x11
    b.lo parse
    adr x8,seeds
    ldr q0,[x8]
    mov v1.16b,v0.16b
    mov w10,#0
    mov w11,#0
    mov w12,#0
next:
    ldr w9,[x20,x10,lsl #2]
    cbz w9,skip
    lsr w13,w9,#22
    cbnz w13,fail
    lsl w9,w9,#10
    orr w9,w9,w10
    offer v0,w11
    mvn w9,w9
    offer v1,w12
skip:
    add w10,w10,#1
    cmp w10,#1000
    b.lo next
    cmp w11,#1024
    b.lo fail
    not v1.16b,v1.16b
    product v0,w10
    product v1,w11
    stp x10,x11,[sp,#-16]!
    adr x0,fmt
    bl _printf
    mov w0,#0
    b _exit
fail:
    mov w0,#1
    b _exit
.p2align 4
seeds: .long 0,1,2,0xffffffff
fmt: .asciz "%u\n%u\n"
.zerofill __DATA,__bss,counts,4000,2
