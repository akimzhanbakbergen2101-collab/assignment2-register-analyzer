# Assignment 2: Register and Memory Operations Analyzer (NASM x86-64)

## A. Project Overview
This program shows how x86-64 registers, memory addressing, processor flags and bitwise operations work.
Its purpose is to run small experiments and check every result in the SASM debugger.

Implemented:
- loading 8-, 16- and 64-bit values into registers, and changing parts of RAX, RBX, RCX and RDX
- register, immediate, direct, register-indirect, based-indexed and displacement addressing
- experiments with ZF, CF, SF and OF
- AND, OR, XOR and NOT on 8-bit values

All results are stored in the `.bss` section.

## B. Register Organization
**General-purpose registers** (RAX, RBX, RCX, RDX, RSI, RDI, R8-R15) hold data and addresses for calculations.
One register can be used in several sizes:

| 64 bits | 32 bits | 16 bits | bits 8-15 | bits 0-7 |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

These are not separate registers. They are parts of the same register, so a change in AL is also a change in RAX.

| Step | RAX | EAX | AX | AH | AL |
|---|---|---|---|---|---|
| start | 0x123456789ABCDEF0 | 0x9ABCDEF0 | 0xDEF0 | 0xDE | 0xF0 |
| `mov al, 0x55` | 0x123456789ABCDE55 | 0x9ABCDE55 | 0xDE55 | 0xDE | 0x55 |
| `mov ax, 0x1122` | 0x123456789ABC1122 | 0x9ABC1122 | 0x1122 | 0x11 | 0x22 |
| `mov eax, 0xAABBCCDD` | 0x00000000AABBCCDD | 0xAABBCCDD | 0xCCDD | 0xCC | 0xDD |

Writing to AL or AX keeps all other bits. Writing to EAX clears the upper 32 bits of RAX. This is a rule of x86-64:
the result of a 32-bit operation is zero-extended to 64 bits, so the CPU does not have to depend on the old upper half.

**Special-purpose registers**

| Register | Role |
|---|---|
| RIP | address of the next instruction |
| RFLAGS | flags: information about the last result (ZF, CF, SF, OF and others) |
| RSP | address of the top of the stack; `push` and `pop` change it by 8 |
| RBP | base of the current stack frame |
| CS | code segment |
| DS | data segment |
| SS | stack segment |
| ES | extra segment |

In 64-bit mode the bases of CS, DS, SS and ES are treated as 0, so the program does not change them.

After each instruction RIP grows by the length of that instruction. Instructions have different lengths,
so RIP does not always grow by the same number. A jump, `call` or `ret` puts a new address into RIP.

![RAX start](docs/screenshots/01_rax_start.png)
![After AL](docs/screenshots/02_after_al.png)
![After AX](docs/screenshots/03_after_ax.png)
![After EAX](docs/screenshots/04_after_eax.png)

## C. Addressing Modes
In NASM the destination is on the left and the source is on the right.

| Instruction | Destination | Source | Source type |
|---|---|---|---|
| `mov rax, rbx` | RAX | RBX | register |
| `mov rcx, 100` | RCX | 100 | immediate |
| `mov rdx, 0x1234` | RDX | 0x1234 | immediate |

A register operand is a value kept in the CPU. An immediate operand is a constant written inside the instruction.

**Effective address = base + index * scale + displacement**

- base: a register with the start address (RBX)
- index: a register with the element number (RCX)
- scale: element size, 1, 2, 4 or 8 (here 8, because `dq` takes 8 bytes)
- displacement: a constant number of bytes

| Mode | Operand | Address | Element | Value |
|---|---|---|---|---|
| direct | `[numbers]` | numbers | numbers[0] | 10 |
| register indirect | `[rbx]` | RBX | numbers[0] | 10 |
| based-indexed | `[rbx + rcx*8]`, RCX = 3 | RBX + 24 | numbers[3] | 40 |
| displacement | `[rbx + 8]` | RBX + 8 | numbers[1] | 20 |
| based-indexed | `[rbx + rcx*8]`, RCX = 2 | RBX + 16 | numbers[2] | 30 |
| base, index and displacement | `[rbx + rcx*8 + 16]`, RCX = 2 | RBX + 32 | numbers[4] | 50 |

`lea rbx, [numbers]` puts the address of the array into RBX. It does not read the value.

![Memory access](docs/screenshots/05_addressing_memory.png)

## D. Processor Flags
- **ZF** is 1 when the result is zero.
- **CF** is 1 when there is an unsigned carry or borrow.
- **SF** is a copy of the most significant bit of the result.
- **OF** is 1 when a signed result does not fit.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

TODO: check these values in SASM

- **25 - 25:** the result is 0, so ZF = 1.
- **3 - 5:** 3 is smaller than 5, so unsigned subtraction needs a borrow and CF = 1. The result is 0xFFFE.
  Its top bit is 1, so SF = 1. As a signed number it is -2, which is correct, so OF = 0.
- **127 + 1:** the signed 8-bit range is from -128 to 127, so 128 does not fit. The result 0x80 means -128, and OF = 1.
  As unsigned, 128 fits into 8 bits, so CF = 0.

CF is about unsigned numbers and OF is about signed numbers. The CPU sets both, and the programmer chooses which one to use.

![Zero Flag](docs/screenshots/06_flags_zf.png)
![Carry and Sign Flags](docs/screenshots/07_flags_cf_sf.png)
![Overflow Flag](docs/screenshots/08_flags_of.png)

## E. Bitwise Operations

| Operation | Operand A | Operand B | Result | A (binary) | B (binary) | Result (binary) |
|---|---|---|---|---|---|---|
| AND | 0x3C | 0x0F | 0x0C | 0011 1100 | 0000 1111 | 0000 1100 |
| OR | 0x3C | 0x0F | 0x3F | 0011 1100 | 0000 1111 | 0011 1111 |
| XOR | 0x3C | 0x0F | 0x33 | 0011 1100 | 0000 1111 | 0011 0011 |
| NOT | 0x3C | - | 0xC3 | 0011 1100 | - | 1100 0011 |

- **AND** gives 1 only when both bits are 1. Bits 2 and 3 stay set.
- **OR** gives 1 when at least one bit is 1. Bits 0-5 are set.
- **XOR** gives 1 when the bits are different. Bits 0, 1, 4 and 5 differ.
- **NOT** has one operand and inverts every bit.

AND, OR and XOR set CF and OF to 0 and change ZF and SF by the result. NOT does not change any flags:
the x86 instruction is defined this way, so after `not al` the flags are still from the XOR before it.

![AND](docs/screenshots/09_and.png)
![OR](docs/screenshots/10_or.png)
![XOR](docs/screenshots/11_xor.png)
![NOT](docs/screenshots/12_not.png)
![Results in memory](docs/screenshots/13_results_memory.png)

## F. How to Compile and Run
Source file: `src/register_analyzer.asm`

1. Open SASM on Windows, go to Settings -> Build and choose mode **x64** and assembler **NASM**.
2. File -> Open -> `src/register_analyzer.asm`.
3. Build -> Build, then Build -> Run. The program prints nothing: the results are in registers and memory.
4. Set breakpoints on the lines marked `BP` and start Debug -> Debug (F5).
5. Use Debug -> Show Registers and Debug -> Show Memory.

## G. Reflection
TODO: write 1-2 paragraphs in your own words

## AI use
Claude Code helped me with the assembly code and the draft of this report.
