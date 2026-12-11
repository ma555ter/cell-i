; ============================================================
; cell_!i — mobius_strip, arity=2, full M504 model
; Branchless FSM: magic division, BMI2 hybrid, IFUNC dispatch
; ============================================================
section .rodata
    global cell_i:data
    cell_i:
        dd 1, 1, 0, 0, 2, 0, 504, 0, 0, 1

    MAGIC_168   equ 0x30C30C31
    SHIFT_168   equ 37
    MAGIC_24    equ 0x55555556
    SHIFT_24    equ 35
    MAGIC_21    equ 0x18618619
    SHIFT_21    equ 33

    PHASE_MOD   equ 168
    LEGATO_MOD  equ 24
    STACCATO    equ 21
    MACROCYCLE  equ 504

section .text

%macro MOD_MUL_MEM 4
    mov  eax, %1
    mov  ecx, eax
    mov  edx, %3
    mul  edx
    shr  edx, (%4 - 32)
    imul edx, %2
    sub  ecx, edx
    mov  eax, ecx
%endmacro

%macro DIV_MUL_MEM 3
    mov  eax, %1
    mov  edx, %2
    mul  edx
    shr  edx, (%3 - 32)
    mov  ecx, edx
%endmacro

%macro MOD_MUL_EAX 3
    mov  ecx, eax
    mov  edx, %2
    mul  edx
    shr  edx, (%3 - 32)
    imul edx, %1
    mov  eax, ecx
    sub  eax, edx
%endmacro

global step_cell_fallback:function hidden
step_cell_fallback:
    cmp  dword [rdi+28], 1
    je   .already_closed
    MOD_MUL_MEM [rdi+36], STACCATO, MAGIC_21, SHIFT_21
    mov  r9d, eax
    mov  eax, [rdi+0]
    and  eax, 1
    mov  eax, [rdi + rax*4 + 16]
    mov  [rdi+0], eax
    MOD_MUL_EAX LEGATO_MOD, MAGIC_24, SHIFT_24
    mov  edx, [rdi+12]
    neg  edx
    xor  eax, edx
    sub  eax, edx
    mov  edx, eax
    sar  edx, 31
    and  edx, LEGATO_MOD
    add  eax, edx
    mov  [rdi+4], eax
    xor  edx, edx
    cmp  r9d, 0
    sete dl
    xor  [rdi+12], edx
    mov  eax, [rdi+0]
    and  eax, 1
    xor  eax, 1
    mov  [rdi+8], eax
    inc  dword [rdi+36]
    MOD_MUL_MEM [rdi+36], PHASE_MOD, MAGIC_168, SHIFT_168
    mov  [rdi+0], eax
    DIV_MUL_MEM [rdi+36], MAGIC_168, SHIFT_168
    cmp  ecx, 3
    jne  .sector_ok
    xor  ecx, ecx
.sector_ok:
    mov  [rdi+32], ecx
    dec  dword [rdi+24]
    jnz  .not_closed
    mov  dword [rdi+28], 1
    mov  eax, 1
    ret
.not_closed:
    xor  eax, eax
    ret
.already_closed:
    mov  eax, 1
    ret

%macro MOD_MULX_MEM 4
    mov  edx, %1
    mov  r8d, %3
    mulx ecx, ecx, r8d
    shr  ecx, (%4 - 32)
    imul ecx, %2
    mov  eax, %1
    sub  eax, ecx
%endmacro

%macro DIV_MULX_MEM 3
    mov  edx, %1
    mov  r8d, %2
    mulx ecx, ecx, r8d
    shr  ecx, (%3 - 32)
%endmacro

global step_cell_mulx:function hidden
step_cell_mulx:
    cmp  dword [rdi+28], 1
    je   .already_closed
    MOD_MULX_MEM [rdi+36], STACCATO, MAGIC_21, SHIFT_21
    mov  r9d, eax
    mov  eax, [rdi+0]
    and  eax, 1
    mov  eax, [rdi + rax*4 + 16]
    mov  [rdi+0], eax
    MOD_MUL_EAX LEGATO_MOD, MAGIC_24, SHIFT_24
    mov  edx, [rdi+12]
    neg  edx
    xor  eax, edx
    sub  eax, edx
    mov  edx, eax
    sar  edx, 31
    and  edx, LEGATO_MOD
    add  eax, edx
    mov  [rdi+4], eax
    xor  edx, edx
    cmp  r9d, 0
    sete dl
    xor  [rdi+12], edx
    mov  eax, [rdi+0]
    and  eax, 1
    xor  eax, 1
    mov  [rdi+8], eax
    inc  dword [rdi+36]
    MOD_MULX_MEM [rdi+36], PHASE_MOD, MAGIC_168, SHIFT_168
    mov  [rdi+0], eax
    DIV_MULX_MEM [rdi+36], MAGIC_168, SHIFT_168
    cmp  ecx, 3
    jne  .sector_ok
    xor  ecx, ecx
.sector_ok:
    mov  [rdi+32], ecx
    dec  dword [rdi+24]
    jnz  .not_closed
    mov  dword [rdi+28], 1
    mov  eax, 1
    ret
.not_closed:
    xor  eax, eax
    ret
.already_closed:
    mov  eax, 1
    ret

global step_cell_resolver:function hidden
step_cell_resolver:
    push rbx
    mov  eax, 7
    xor  ecx, ecx
    cpuid
    bt   ebx, 8
    jnc  .use_fallback
    lea  rax, [rel step_cell_mulx]
    pop  rbx
    ret
.use_fallback:
    lea  rax, [rel step_cell_fallback]
    pop  rbx
    ret

global step_cell:function
.type   step_cell, @gnu_indirect_function
.set    step_cell, step_cell_resolver
