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

    ; ========== END ==========
    xor eax, eax                        ; BP 16: check all results in memory; return 0
    pop rbx
    pop rbp
    ret
