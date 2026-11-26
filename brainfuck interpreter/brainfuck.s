.global brainfuck
#memory space for 
.section .bss
    .lcomm array, 30000 #30k cells, initially initialised with the value 0

.section .text
brainfuck:
    # 1. Salvarea registrelor callee-saved si alinierea stivei la 16 octeti
    #    (4 push-uri x 8 octeti = 32 octeti, mentine stiva aliniata la 16)
    #CALLER-SAVED: RAX,RCX,RDX,RDI,RSI,R8-R11
	#CALEE-SAVED: RBX,RSP,RBP,R12-R15
    #epilogue 
    #allign the stack by 16bits
    pushq   %rbp #push base pointer
    pushq   %rbx #the pointer of the data, memory bandwidth
    pushq   %r12 #instruction pointer
    subq    $8,%rsp #allign the stack by 16bits
    movq    %rdi, %r12
    movq    $array, %rbx
# !!!! I cannot use rdi because it will be destroyed once I call putchar or getchar

bucla_interpretare: #main loop from the 
    movb   (%r12), %al #reading current character from the code
    cmpb   $0, %al#to check if I got the final of the code
    je    final_subrutine #I got to the final of the code, terminate the loop     

    cmpb    $'>', %al 
    je      right_operator

    cmpb    $'<', %al
    je      left_operator

    cmpb    $'+', %al
    je      add_operator

    cmpb    $'-', %al
    je      subtract_operator

    cmpb    $'.', %al
    je      print_operator

    cmpb    $',', %al
    je      read_operator

    cmpb    $'[', %al
    je      loop_start_operator

    cmpb    $']', %al
    je      loop_finish_operator
    jmp     next_character_in_code #if there is any other operator in the file, than it is ignored
        # not sure if there should be, but if it is, then it will be skipped
right_operator:# >
    incq    %rbx #i have to incremeant the pointer of the data
    jmp     next_character_in_code #go to the next character in the code
left_operator: # <
    decq    %rbx# I have to decrement the pointer of the data
    jmp     next_character_in_code#go to the next character in the code
add_operator:# +
    incb    (%rbx) #increment the value that is stored in that cell
    #!!! if the value is 255, it will go to 0 (overflow)
    jmp     next_character_in_code #go to the next character
subtract_operator:# -
    decb    (%rbx) #decrement that value stored in the cell
    #! if the value is 0, it will go to 255(underflow )
    jmp     next_character_in_code # go to the next character
print_operator:# .
    movzbq  (%rbx), %rdi#move the curent byte as argument to rdi
    call    putchar #calling putchar from C to print the ascii character
    jmp     next_character_in_code#go to the next character
read_operator:                     # ,
    call    getchar#it reads the character and saves it to %rax
    movb    %al, (%rbx)#saving the value and moving it the curent cell value
    jmp     next_character_in_code# go to the next character

#loop:
#[ this begins the loop
#] this ends the loop
loop_start_operator:                 # [
    cmpb    $0, (%rbx)
    jne     next_character_in_code  # Daca celula != 0, continuam executia normal

    # Daca celula == 0, sarim inainte pana la ']' pereche
    movq    $1, %rcx            # %rcx = contor de paranteze deschise
look_for_closing:
    incq    %r12
    movb    (%r12), %al

    cmpb    $'[', %al
    je      add_open

    cmpb    $']', %al
    je      decrease_closed

    jmp     look_for_closing

add_open:
    incq    %rcx
    jmp     look_for_closing

decrease_closed:
    decq    %rcx
    jnz     look_for_closing
    jmp     next_character_in_code  # Am gasit ']' pereche cand %rcx ajunge la 0

loop_finish_operator:                 # ]
    cmpb    $0, (%rbx)
    je      next_character_in_code  # Daca celula == 0, iesim din bucla

    # Daca celula != 0, sarim inapoi pana la '[' pereche
    movq    $1, %rcx            # %rcx = contor
look_for_opened:
    decq    %r12
    movb    (%r12), %al

    cmpb    $']', %al
    je      add_closed

    cmpb    $'[', %al
    je      subtract_opened

    jmp     look_for_opened

add_closed:
    incq    %rcx
    jmp     look_for_opened

subtract_opened:
    decq    %rcx
    jnz     look_for_opened
    jmp     next_character_in_code #I found the group '[' when rcx gets to 0
next_character_in_code:
    incq    %r12
    jmp     bucla_interpretare 
final_subrutine: #finalising the code
    addq    $8, %rsp #the stack had to be aligned by 16bits so we have to add them back
    popq    %r12   #restore the initial value from r12(callee saved)
    popq    %rbx    #restore the initial value from rbx(callee saved)
    popq    %rbp   
    ret  #restore to the initial code
