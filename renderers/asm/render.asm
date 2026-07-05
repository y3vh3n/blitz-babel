BITS 64

%macro EMIT3 1
    mov rax, %1
    xor rdx, rdx
    mov rcx, 100
    div rcx
    test rax, rax
    jz %%no_hundreds
    add al, '0'
    mov [rbx], al
    inc rbx
    mov rax, rdx
    xor rdx, rdx
    mov rcx, 10
    div rcx
    add al, '0'
    mov [rbx], al
    inc rbx
    jmp %%emit_ones
%%no_hundreds:
    mov rax, rdx
    xor rdx, rdx
    mov rcx, 10
    div rcx
    test rax, rax
    jz %%no_tens
    add al, '0'
    mov [rbx], al
    inc rbx
%%no_tens:
%%emit_ones:
    add dl, '0'
    mov [rbx], dl
    inc rbx
%endmacro

section .bss
    vals    resq 4
    outbuf  resb 400000

section .data
    header      db "P3", 10, "240 120", 10, "255", 10
    header_len  equ $ - header

section .text
global _start

_start:
    mov rbp, rsp                  ; [rbp]=argc [rbp+8]=argv0 [rbp+16]=argv1 ...

    mov rdi, [rbp+16]
    call atoi
    mov [vals+0], rax

    mov rdi, [rbp+24]
    call atoi
    mov [vals+8], rax

    mov rdi, [rbp+32]
    call atoi
    mov [vals+16], rax

    mov rdi, [rbp+40]
    call atoi
    mov [vals+24], rax

    lea rbx, [outbuf]
    lea rsi, [header]
    mov rcx, header_len
.copy_header:
    mov al, [rsi]
    mov [rbx], al
    inc rsi
    inc rbx
    dec rcx
    jnz .copy_header

    xor r12, r12                  ; y
.y_loop:
    cmp r12, 120
    jge .y_done

    xor r13, r13                  ; x
.x_loop:
    cmp r13, 240
    jge .x_done

    mov r8, 13
    mov r9, 17
    mov r10, 23

    xor r14, r14                  ; bar index
.bar_loop:
    cmp r14, 4
    jge .bar_done

    mov rax, r14
    imul rax, 60
    add rax, 20                    ; barx

    mov r15, [vals + r14*8]        ; v

    cmp r13, rax
    jl .bar_next
    mov rdx, rax
    add rdx, 30
    cmp r13, rdx
    jge .bar_next

    mov rax, r15
    imul rax, 90
    add rax, 50
    xor rdx, rdx
    mov rcx, 100
    div rcx                         ; rax = h
    mov r11, rax

    mov rdx, 110
    sub rdx, r11
    cmp r12, rdx
    jl .bar_next
    cmp r12, 110
    jge .bar_next

    cmp r15, 20
    jl .t_verybad
    cmp r15, 35
    jl .t_bad
    cmp r15, 50
    jl .t_below
    cmp r15, 65
    jl .t_avg
    cmp r15, 80
    jl .t_good
    cmp r15, 92
    jl .t_vgood
    mov r8, 190
    mov r9, 90
    mov r10, 220
    jmp .bar_next
.t_verybad:
    mov r8, 128
    mov r9, 128
    mov r10, 128
    jmp .bar_next
.t_bad:
    mov r8, 200
    mov r9, 60
    mov r10, 60
    jmp .bar_next
.t_below:
    mov r8, 220
    mov r9, 140
    mov r10, 40
    jmp .bar_next
.t_avg:
    mov r8, 220
    mov r9, 210
    mov r10, 60
    jmp .bar_next
.t_good:
    mov r8, 110
    mov r9, 200
    mov r10, 90
    jmp .bar_next
.t_vgood:
    mov r8, 70
    mov r9, 190
    mov r10, 210

.bar_next:
    inc r14
    jmp .bar_loop
.bar_done:

    EMIT3 r8
    mov byte [rbx], ' '
    inc rbx
    EMIT3 r9
    mov byte [rbx], ' '
    inc rbx
    EMIT3 r10
    mov byte [rbx], 10
    inc rbx

    inc r13
    jmp .x_loop
.x_done:
    inc r12
    jmp .y_loop
.y_done:

    mov rax, 1
    mov rdi, 1
    lea rsi, [outbuf]
    mov rdx, rbx
    sub rdx, rsi
    syscall

    mov rax, 60
    xor rdi, rdi
    syscall

atoi:
    xor rax, rax
.atoi_loop:
    movzx rcx, byte [rdi]
    cmp rcx, 0
    je .atoi_done
    cmp rcx, '0'
    jl .atoi_done
    cmp rcx, '9'
    jg .atoi_done
    sub rcx, '0'
    imul rax, rax, 10
    add rax, rcx
    inc rdi
    jmp .atoi_loop
.atoi_done:
    ret
