.globl __start

.rodata
    msg0: .string "This is HW1-2: \n"
    msg1: .string "Enter shift: "
    msg2: .string "Plaintext: "
    msg3: .string "Ciphertext: "
.text

################################################################################
  # print_char function
  # Usage: 
  #     1. Store the beginning address in x20
  #     2. Use "j print_char"
  #     The function will print the string stored from x20 
  #     When finish, the whole program with return value 0

print_char:
    addi a0, x0, 4
    la a1, msg3
    ecall
  
    add a1,x0,x20
    ecall

  # Ends the program with status code 0
    addi a0,x0,10
    ecall
    
################################################################################

__start:
  # Prints msg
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
    add a6, a0, x0
    
  # Prints msg2
    addi a0, x0, 4
    la a1, msg2
    ecall
    
    addi a0,x0,8
    li a1, 0x10180  # origin: 0x10150
    addi a2,x0,2047
    ecall
  # Load address of the input string into a0
    add a0,x0,a1


################################################################################ 
  # Write your main function here. 
  # a0 stores the begining Plaintext
  # x16 stores the shift
  # Do store 66048(0x10200) into x20 
  # ex. j print_char
 
    add  x9, x0, x0     #x9=i=0
    add  x14, x0, x0    #counter x14=0
    li   x20, 0x10200
    
    addi sp, sp, -8
    sw   x20, 0(sp)
    
    jal  x1, func_loop
    
    lw   x20, 0(sp)
    addi sp, sp, 8
    j    print_char
    
      
    
func_loop:
    add  x8, a0, x9     #x8 = addr of n[i]
    lbu  x13, 0(x8)     #x13 = n[i]
    add  x7, x20, x9
    li   x15, 96
    blt  x15, x13, L1   #n[i] = a ~ z
    li   x15, 32
    beq  x13, x15, L2   #n[i] = 0 go to L2
    li   x15, 10
    beq  x13, x15, L3   #n[i] = \n go to L3
    
L1:
    li x28, 122         #x28 = 'z'
    li x29, 97          #x29 = 'a'
    add x30, x13, x16

    blt x28, x30, L4    #n[i] + shift > 'z'
    blt x30, x29, L5    #n[i] + shift < 'a'
    
    add  x13, x13, x16  #n[i] += shift
    sb   x13, 0(x7)     #store in x20
    addi x9, x9, 1      #i++
    
    jal  x0, func_loop
    
     
L2:
    add  x13, x13, x14 
    li   x15, 16 
    add  x13, x13, x15
    sb   x13, 0(x7)
    addi x14, x14, 1    #counter++
    addi x9, x9, 1      #i++
    jal  x0, func_loop
    
L3:
    sb   x13, 0(x7) 
    jr   x1 

L4:  
    addi x13, x13, -26
    add  x13, x13, x16  #n[i] += shift
    sb   x13, 0(x7)     #store in x20
    addi x9, x9, 1      #i++
    jal  x0, func_loop

L5:
    addi x13, x13, 26
    add  x13, x13, x16  #n[i] += shift
    sb   x13, 0(x7)     #store in x20
    addi x9, x9, 1      #i++
    jal  x0, func_loop
################################################################################

