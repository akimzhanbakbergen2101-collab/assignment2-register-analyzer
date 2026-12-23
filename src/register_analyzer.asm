; register_analyzer.asm
; Assignment 2: registers, addressing modes, flags, bitwise operations
; NASM x86-64, SASM
;
; "BP n" marks the line for breakpoint n. The debugger stops BEFORE that line
; runs, so the registers and flags still show the result of the line above.

default rel                             ; RIP-relative addresses for variables

ELEMENT_SIZE equ 8                      ; size of one dq element in bytes

section .data
    ; 1) registers
    value_a         dq 100
    value_b         dq 250
    value_c         dq 500
    byte_data       db 0x3A
    word_data       dw 0x1234

    ; 2) addressing modes
    numbers         dq 10, 20, 30, 40, 50

    ; 4) bitwise operations
    bit_a           db 0x3C             ; 0011 1100
    bit_b           db 0x0F             ; 0000 1111

section .bss
    ; 1) register experiments
    loaded_a        resq 1              ; 100
    loaded_b        resq 1              ; 250
    loaded_c        resq 1              ; 500
    loaded_byte     resb 1              ; 0x3A
    loaded_word     resw 1              ; 0x1234
    rax_start       resq 1              ; 0x123456789ABCDEF0
    rax_after_al    resq 1              ; 0x123456789ABCDE55
    rax_after_ax    resq 1              ; 0x123456789ABC1122
    rax_after_eax   resq 1              ; 0x00000000AABBCCDD
    rbx_after_bh    resq 1              ; 0x1111111111115511
    rcx_after_cx    resq 1              ; 0x2222222222225566
    rdx_after_edx   resq 1              ; 0x0000000055667788

    ; 2) values read from the array
    direct_value    resq 1              ; numbers[0] = 10
    indirect_value  resq 1              ; numbers[0] = 10
    indexed_value   resq 1              ; numbers[3] = 40
    second_element  resq 1              ; numbers[1] = 20
    third_element   resq 1              ; numbers[2] = 30
    fifth_element   resq 1              ; numbers[4] = 50

    ; 3) results of the flag experiments
    zero_result     resq 1              ; 0
    borrow_result   resw 1              ; 0xFFFE
    overflow_result resb 1              ; 0x80

    ; 4) results of the bitwise operations
    and_result      resb 1              ; 0x0C
    or_result       resb 1              ; 0x3F
    xor_result      resb 1              ; 0x33
    not_result      resb 1              ; 0xC3

section .text
global main

main:
    push rbp
    mov rbp, rsp                        ; for correct debugging in SASM
    push rbx                            ; RBX must be restored before return

    ; ========== 1) REGISTERS ==========
    ; ---------- Task 1: load the variables ----------
    mov rax, [value_a]                  ; RAX = 100
    mov rbx, [value_b]                  ; RBX = 250
    mov rcx, [value_c]                  ; RCX = 500
    mov [loaded_a], rax                 ; save RAX: loading AL changes its low byte
    mov [loaded_b], rbx
    mov [loaded_c], rcx
    mov al, [byte_data]                 ; AL = 0x3A
    mov dx, [word_data]                 ; DX = 0x1234
    mov [loaded_byte], al               ; BP 1
    mov [loaded_word], dx

    ; ---------- Task 2: RAX, EAX, AX, AH, AL ----------
    mov rax, 0x123456789ABCDEF0
    mov [rax_start], rax                ; BP 2: EAX=9ABCDEF0 AX=DEF0 AH=DE AL=F0
    mov al, 0x55                        ; changes only bits 0-7
    mov [rax_after_al], rax             ; BP 3
    mov ax, 0x1122                      ; changes only bits 0-15
    mov [rax_after_ax], rax             ; BP 4
    mov eax, 0xAABBCCDD                 ; also clears bits 32-63
    mov [rax_after_eax], rax            ; BP 5

    ; the same rules for RBX, RCX and RDX
    mov rbx, 0x1111111111111111
    mov bh, 0x55                        ; changes only bits 8-15
    mov [rbx_after_bh], rbx
    mov rcx, 0x2222222222222222
    mov cx, 0x5566                      ; changes only bits 0-15
    mov [rcx_after_cx], rcx
    mov rdx, 0x3333333333333333
    mov edx, 0x55667788                 ; also clears bits 32-63
    mov [rdx_after_edx], rdx            ; BP 6

    ; ========== 2) ADDRESSING MODES ==========
    ; ---------- Part A: register and immediate ----------
    mov rax, rbx                        ; register -> register
    mov rcx, 100                        ; immediate -> register
    mov rdx, 0x1234                     ; immediate -> register

    ; ---------- Part B, Task 1: direct ----------
    mov rax, [numbers]                  ; BP 7, RAX = numbers[0] after this line
    mov [direct_value], rax

    ; ---------- Part B, Task 2: register indirect ----------
    lea rbx, [numbers]                  ; RBX = address of the array, not its value
    mov rax, [rbx]                      ; address = RBX
    mov [indirect_value], rax

    ; ---------- Part B, Task 3: based-indexed ----------
    mov rcx, 3                          ; index
    mov rax, [rbx + rcx*ELEMENT_SIZE]   ; address = RBX + 3*8 = RBX + 24
    mov [indexed_value], rax

    ; ---------- Part B, Task 4: displacement ----------
    mov rax, [rbx + ELEMENT_SIZE]       ; numbers[1]: address = RBX + 8
    mov [second_element], rax
    mov rcx, 2
    mov rax, [rbx + rcx*ELEMENT_SIZE]   ; numbers[2]: address = RBX + 2*8 = RBX + 16
    mov [third_element], rax
    mov rax, [rbx + rcx*ELEMENT_SIZE + 2*ELEMENT_SIZE] ; numbers[4]: RBX + 2*8 + 16 = RBX + 32
    mov [fifth_element], rax

    ; ========== 3) PROCESSOR FLAGS ==========
    ; MOV does not change flags, so saving the result is safe
    ; ---------- Part A: Zero Flag ----------
    mov rax, 25                         ; BP 8: check the array values in memory
    sub rax, 25                         ; RAX = 0
    mov [zero_result], rax              ; BP 9: ZF=1 CF=0 SF=0 OF=0

    ; ---------- Parts B and C: Carry Flag and Sign Flag ----------
    mov ax, 3
    sub ax, 5                           ; AX = 0xFFFE (65534 unsigned, -2 signed)
    mov [borrow_result], ax             ; BP 10: ZF=0 CF=1 SF=1 OF=0

    ; ---------- Part D: Overflow Flag ----------
    mov al, 127                         ; largest signed 8-bit number
    add al, 1                           ; AL = 0x80 (128 unsigned, -128 signed)
    mov [overflow_result], al           ; BP 11: ZF=0 CF=0 SF=1 OF=1

    ; ========== 4) BITWISE OPERATIONS ==========
    mov al, [bit_a]
    and al, [bit_b]                     ; 1 only where both bits are 1
    mov [and_result], al                ; BP 12: AL = 0x0C

    mov al, [bit_a]
    or al, [bit_b]                      ; 1 where at least one bit is 1
    mov [or_result], al                 ; BP 13: AL = 0x3F

    mov al, [bit_a]
    xor al, [bit_b]                     ; 1 where the bits are different
    mov [xor_result], al                ; BP 14: AL = 0x33

    mov al, [bit_a]
    not al                              ; every bit is inverted, flags do not change
    mov [not_result], al                ; BP 15: AL = 0xC3, flags are still from XOR

    ; ========== END ==========
    xor eax, eax                        ; BP 16: check all results in memory; return 0
    pop rbx
    pop rbp
    ret
