.globl __start

.rodata
    msg0: .string "This is HW1-1: T(n) = 5T(n/2) + 6n + 4, T(1) = 2\n"
    msg1: .string "Enter a number: "
    msg2: .string "The result is: "

.text


__start:
  # Prints msg0
    addi a0, x0, 4
    la a1, msg0
    ecall

  # Prints msg1
    addi a0, x0, 4
    la a1, msg1
    ecall

  # Reads an int
    addi a0, x0, 5
    ecall

################################################################################ 
  # Write your main function here. 
  # Input n is in a0. You should store the result T(n) into t0
  # HW1-1 T(n) = 5T(n/2) + 6n + 4, T(1) = 2, round down the result of division
  # ex. addi t0, a0, 1

    jal  ra, recur 
    mv   t0, a0
    jal  ra, result
    
recur:
    addi sp, sp, -16
    sw   ra, 8(sp)
    sw   a0, 0(sp)

    addi a2, a0, 0
    li   a3, 2
    blt  a2, a3, return

    srli a0, a2, 1  #a0 = n/2
    jal  ra, recur  #a1 = f(n/2)

    slli a2, a0, 2  #a2 = 4f(n/2)
    add  a2, a2, a0 #a2 = 5f(n/2)
    lw   a0, 0(sp)
    slli a3, a0, 2  #a3 = 4n
    add  a3, a3, a0 #a3 = 5n
    add  a3, a3, a0 #a3 = 6n
    li   a4, 4      #a4 = 4
    add  a0, a2, a3
    add  a0, a0, a4
    
    lw   ra, 8(sp)
    addi sp, sp, 16
    jr   ra
    
return:
    li   a0, 2
    addi sp, sp, 16
    jr   ra

################################################################################

result:
  # Prints msg2
    addi a0, x0, 4
    la a1, msg2
    ecall

  # Prints the result in t0
    addi a0, x0, 1
    add a1, x0, t0
    ecall
    
  # Ends the program with status code 0
    addi a0, x0, 10
    ecall