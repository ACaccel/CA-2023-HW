.data
    n: .word 10
    
.text
.globl __start

FUNCTION:
    # Todo: Define your own function in HW1
    # You should store the output into x10
    addi x6, x1, 0
    jal  x1, recur 
    #mv   t0, x10
    addi x1, x6, 0
    jr   x1
    
recur:
    addi sp, sp, -16
    sw   x1, 8(sp)
    sw   x10, 0(sp)

    addi x12, x10, 0
    li   x13, 2
    blt  x12, x13, return

    srai x10, x12, 1  #x10 = n/2
    jal  x1, recur  #x11 = f(n/2)

    slli x12, x10, 2  #x12 = 4f(n/2)
    add  x12, x12, x10 #x12 = 5f(n/2)
    lw   x10, 0(sp)
    slli x13, x10, 2  #x13 = 4n
    add  x13, x13, x10 #x13 = 5n
    add  x13, x13, x10 #x13 = 6n
    li   x14, 4      #x14 = 4
    add  x10, x12, x13
    add  x10, x10, x14
    
    lw   x1, 8(sp)
    addi sp, sp, 16
    jr   x1
    
return:
    li   x10, 2
    addi sp, sp, 16
    jr   x1

# Do NOT modify this part!!!
__start:
    la   t0, n
    lw   x10, 0(t0)
    jal  x1,FUNCTION
    la   t0, n
    sw   x10, 4(t0)
    addi x10,x0,10
    ecall