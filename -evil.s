# WON Native Backend (x86_64 Linux ELF64, System V AMD64 ABI)
.text

.globl won_String__drop
.p2align 4
won_String__drop:
    pushq %rbx
    movq %rdi, %rbx
L_f12_b92:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jbe L_f12_b94
L_f12_b93:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %rbx
    movq $0, (%rbx)
    jmp L_f12_b95
L_f12_b94:
L_f12_b95:
    xorl %eax, %eax
    popq %rbx
    ret

.globl won___won_mod_std_strings_string__string_reserve
.p2align 4
won___won_mod_std_strings_string__string_reserve:
    pushq %rbx
    pushq %r12
    subq $8, %rsp
    movq %rdi, %rbx
    movq %rsi, %r8
L_f14_b97:
    movq $-1, %r9
    movq 8(%rbx), %r10
    movq %r9, %r11
    subq %r10, %r11
    cmpq %r11, %r8
    jae L_f14_b98
L_f14_b99:
    movq 8(%rbx), %r10
    addq %r8, %r10
    leaq 1(%r10), %r11
    movq 16(%rbx), %r8
    cmpq %r8, %r11
    jbe L_f14_b101
L_f14_b102:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f14_b105
L_f14_b104:
    movl $32, %r10d
    movq %r10, %rdi
    jmp L_f14_b106
L_f14_b105:
    movq %r8, %rdi
L_f14_b106:
    movq %rdi, %r8
.p2align 5
L_f14_b107:
    cmpq %r11, %r8
    setb %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f14_b107_else
    jmp L_f14_b108
L_f14_b107_else:
    movq %r8, %r12
    jmp L_f14_b109
L_f14_b108:
    movl $2, %r10d
    movq %r9, %rax
    xorq %rdx, %rdx
    divq %r10
    movq %rax, %rdi
    cmpq %rdi, %r8
    jbe L_f14_b111
    jmp L_f14_b110
.p2align 5
L_f14_b109:
    movq 16(%rbx), %r10
    testq %r10, %r10
    jne L_f14_b114
    jmp L_f14_b113
L_f14_b110:
    movq %r11, %r12
    jmp L_f14_b109
L_f14_b111:
    leaq (%r8,%r8,1), %r8
    jmp L_f14_b107
L_f14_b113:
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_alloc
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f14_b115
L_f14_b114:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r8
    movq %r8, %r9
L_f14_b115:
    testq %r9, %r9
    jne L_f14_b117
    jmp L_f14_b116
L_f14_b98:
    xorl %eax, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret
L_f14_b101:
    movl $1, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret
L_f14_b116:
    xorl %eax, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret
L_f14_b117:
    movq %r9, (%rbx)
    movq %r12, 16(%rbx)
    movl $1, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret

.globl won___won_mod_std_strings_string__string_push_bytes
.p2align 4
won___won_mod_std_strings_string__string_push_bytes:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %rbx
    movq %rsi, %r12
    movq %rdx, %r13
L_f15_b119:
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f15_b121
L_f15_b120:
    xorl %eax, %eax
    popq %r13
    popq %r12
    popq %rbx
    ret
L_f15_b121:
    testq %r13, %r13
    jbe L_f15_b124
L_f15_b123:
    movq (%rbx), %r8
    movq 8(%rbx), %r9
    movq %r8, %r10
    addq %r9, %r10
    movq %r10, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f15_b125
L_f15_b124:
L_f15_b125:
    movq (%rbx), %r8
    movq 8(%rbx), %r9
    movb $0, (%r8,%r9,1)
    movl $1, %eax
    popq %r13
    popq %r12
    popq %rbx
    ret

.globl won___won_mod_std_strings_string__string_push_str
.p2align 4
won___won_mod_std_strings_string__string_push_str:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f16_b3132:
    leaq -48(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -48(%rbp), %r12
    leaq -48(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f16_b3135
L_f16_b3134:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f16_b3140
L_f16_b3135:
    testq %r13, %r13
    jbe L_f16_b3138
L_f16_b3137:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f16_b3139
L_f16_b3138:
L_f16_b3139:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f16_b3140:
    movq %r9, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_push_byte
.p2align 4
won___won_mod_std_strings_string__string_push_byte:
    pushq %rbx
    pushq %r12
    subq $8, %rsp
    movq %rdi, %rbx
    movq %rsi, %r12
L_f17_b127:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f17_b129
L_f17_b128:
    xorl %eax, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret
L_f17_b129:
    movq (%rbx), %r8
    movq 8(%rbx), %r9
    movq %r12, %rcx
    movb %cl, (%r8,%r9,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r9
    movb $0, (%r8,%r9,1)
    movl $1, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret

.globl won___won_mod_std_strings_string__string_from_bytes
.p2align 4
won___won_mod_std_strings_string__string_from_bytes:
    pushq %rbp
    movq %rsp, %rbp
    subq $160, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r12
    movq %rdx, %r13
L_f18_b3152:
    leaq -72(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -96(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -96(%rbp), %r14
    movq %r14, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f18_b3155
L_f18_b3154:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f18_b3160
L_f18_b3155:
    testq %r13, %r13
    jbe L_f18_b3158
L_f18_b3157:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r13, %r8
    movq %r8, 8(%r14)
    jmp L_f18_b3159
L_f18_b3158:
L_f18_b3159:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f18_b3160:
    leaq -96(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_from
.p2align 4
won___won_mod_std_strings_string__string_from:
    pushq %rbp
    movq %rsp, %rbp
    subq $208, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f19_b3168:
    leaq -56(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -80(%rbp), %r12
    movq -56(%rbp), %r13
    leaq -56(%rbp), %r8
    movq 8(%r8), %r14
    leaq -120(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -144(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -144(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f19_b3172
L_f19_b3171:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f19_b3177
L_f19_b3172:
    testq %r14, %r14
    jbe L_f19_b3175
L_f19_b3174:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f19_b3176
L_f19_b3175:
L_f19_b3176:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f19_b3177:
    leaq -144(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %rbx, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_push_i64
.p2align 4
won___won_mod_std_strings_string__string_push_i64:
    pushq %rbx
    pushq %r12
    subq $8, %rsp
    movq %rdi, %rbx
    movq %rsi, %r12
L_f20_b135:
    movq %rbx, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f20_b137
L_f20_b136:
    xorl %eax, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret
L_f20_b137:
    movq (%rbx), %r8
    movq 8(%rbx), %r9
    movq %r8, %r10
    addq %r9, %r10
    movq 16(%rbx), %r8
    movq 8(%rbx), %r9
    movq %r8, %r11
    subq %r9, %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_i64_to_str
    movq %rax, %r8
    movq 8(%rbx), %r9
    addq %r8, %r9
    movq %r9, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r9
    movb $0, (%r8,%r9,1)
    movl $1, %eax
    addq $8, %rsp
    popq %r12
    popq %rbx
    ret

.globl won___won_mod_std_strings_string__string_push_bool
.p2align 4
won___won_mod_std_strings_string__string_push_bool:
    pushq %rbp
    movq %rsp, %rbp
    subq $192, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f22_b3200:
    testq %r8, %r8
    je L_f22_b3212
L_f22_b3201:
    leaq -56(%rbp), %r8
    leaq L_str_0(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $4, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -96(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -96(%rbp), %r12
    leaq -96(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f22_b3205
L_f22_b3204:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f22_b3210
L_f22_b3205:
    testq %r13, %r13
    jbe L_f22_b3208
L_f22_b3207:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f22_b3209
L_f22_b3208:
L_f22_b3209:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f22_b3210:
    movq %r9, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq %rbp, %rsp
    popq %rbp
    ret
L_f22_b3212:
    leaq -72(%rbp), %r8
    leaq L_str_1(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $5, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -152(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -152(%rbp), %r12
    leaq -152(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f22_b3217
L_f22_b3216:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f22_b3222
L_f22_b3217:
    testq %r13, %r13
    jbe L_f22_b3220
L_f22_b3219:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f22_b3221
L_f22_b3220:
L_f22_b3221:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f22_b3222:
    movq %r9, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_eq_str
.p2align 4
won___won_mod_std_strings_string__string_eq_str:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
    movq %rbx, -8(%rbp)
    movq %rdi, %r8
    movq %rsi, %r9
L_f29_b3381:
    leaq -32(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq (%r8), %r10
    movq 8(%r8), %r11
    movq -32(%rbp), %rbx
    leaq -32(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r11
    je L_f29_b3384
L_f29_b3383:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f29_b3389
L_f29_b3384:
    testq %r11, %r11
    jne L_f29_b3387
L_f29_b3386:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f29_b3389
L_f29_b3387:
    movq %r10, %rdi
    movq %rbx, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %r9
L_f29_b3389:
    movq %r9, %rax
    movq -8(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_starts_with
.p2align 4
won___won_mod_std_strings_string__string_starts_with:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
    movq %rbx, -8(%rbp)
    movq %rdi, %r8
    movq %rsi, %r9
L_f30_b3390:
    leaq -32(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -32(%rbp), %r9
    movq 8(%r9), %r10
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jbe L_f30_b3392
L_f30_b3391:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret
L_f30_b3392:
    movq (%r8), %r11
    movq -32(%rbp), %rbx
    cmpq %r10, %r10
    je L_f30_b3396
L_f30_b3395:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f30_b3401
L_f30_b3396:
    testq %r10, %r10
    jne L_f30_b3399
L_f30_b3398:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f30_b3401
L_f30_b3399:
    movq %r11, %rdi
    movq %rbx, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %r9
L_f30_b3401:
    movq %r9, %rax
    movq -8(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_contains
.p2align 4
won___won_mod_std_strings_string__string_contains:
    pushq %rbp
    movq %rsp, %rbp
    subq $128, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f32_b3414:
    leaq -64(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -64(%rbp), %r8
    movq 8(%r8), %r12
    testq %r12, %r12
    je L_f32_b3415
L_f32_b3416:
    movq 8(%rbx), %r8
    cmpq %r8, %r12
    ja L_f32_b3418
L_f32_b3419:
    movq -64(%rbp), %r13
    xorl %r8d, %r8d
    cmpq %r12, %r12
    setne %al
    movzbq %al, %r14
    movq %r8, %r15
.p2align 5
L_f32_b3421:
    movq %r15, %r8
    addq %r12, %r8
    movq 8(%rbx), %r9
    cmpq %r9, %r8
    ja L_f32_b3431
L_f32_b3422:
    movq (%rbx), %r8
    movq %r8, %r10
    addq %r15, %r10
    testq %r14, %r14
    je L_f32_b3425
L_f32_b3424:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f32_b3430
L_f32_b3425:
    testq %r12, %r12
    jne L_f32_b3428
L_f32_b3427:
    movl $1, %r8d
    movq %r8, %r9
L_f32_b3430:
    testq %r9, %r9
    jne L_f32_b3432
L_f32_b3433:
    addq $1, %r15
    jmp L_f32_b3421
L_f32_b3415:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f32_b3418:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f32_b3428:
    movq %r10, %rdi
    movq %r13, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %r9
    jmp L_f32_b3430
L_f32_b3431:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f32_b3432:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_trim
.p2align 4
won___won_mod_std_strings_string__string_trim:
    pushq %rbp
    movq %rsp, %rbp
    subq $256, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f34_b3487:
    xorl %r9d, %r9d
    movq 8(%r8), %r10
    movq %r9, %r11
.p2align 5
L_f34_b3488:
    cmpq %r10, %r11
    setb %al
    movzbq %al, %rsi
    xorl %edx, %edx
    testq %rsi, %rsi
    je L_f34_b3488_else
    jmp L_f34_b3491
L_f34_b3488_else:
    movq %rdx, %r9
    jmp L_f34_b3500
.p2align 5
L_f34_b3489:
    addq $1, %r11
    jmp L_f34_b3488
.p2align 5
L_f34_b3490:
    movq %r10, %rdi
    jmp L_f34_b3501
L_f34_b3491:
    movq (%r8), %rsi
    movzbq (%rsi,%r11,1), %rdx
    movzbq %dl, %rdx
    movzbq %dl, %rdx
    cmpq $32, %rdx
    sete %al
    movzbq %al, %r12
    movl $1, %esi
    testq %r12, %r12
    je L_f34_b3493
    movq %rsi, %r13
    jmp L_f34_b3494
L_f34_b3493:
    cmpq $9, %rdx
    sete %al
    movzbq %al, %r12
    movq %r12, %r13
L_f34_b3494:
    movl $1, %esi
    testq %r13, %r13
    je L_f34_b3495
    movq %rsi, %r12
    jmp L_f34_b3496
L_f34_b3495:
    cmpq $10, %rdx
    sete %al
    movzbq %al, %r13
    movq %r13, %r12
L_f34_b3496:
    movl $1, %esi
    testq %r12, %r12
    je L_f34_b3497
    movq %rsi, %r13
    jmp L_f34_b3498
L_f34_b3497:
    cmpq $13, %rdx
    sete %al
    movzbq %al, %r12
    movq %r12, %r13
L_f34_b3498:
    movq %r13, %r9
L_f34_b3500:
    testq %r9, %r9
    je L_f34_b3490
    jmp L_f34_b3489
.p2align 5
L_f34_b3501:
    cmpq %r11, %rdi
    seta %al
    movzbq %al, %r10
    xorl %esi, %esi
    testq %r10, %r10
    je L_f34_b3501_else
    jmp L_f34_b3504
L_f34_b3501_else:
    movq %rsi, %r9
    jmp L_f34_b3513
.p2align 5
L_f34_b3502:
    subq $1, %rdi
    jmp L_f34_b3501
.p2align 5
L_f34_b3503:
    cmpq %rdi, %r11
    jb L_f34_b3515
    jmp L_f34_b3514
L_f34_b3504:
    movq (%r8), %r10
    leaq -1(%rdi), %rdx
    movzbq (%r10,%rdx,1), %rsi
    movzbq %sil, %rsi
    movzbq %sil, %rsi
    cmpq $32, %rsi
    sete %al
    movzbq %al, %rdx
    movl $1, %r10d
    testq %rdx, %rdx
    je L_f34_b3506
    movq %r10, %r12
    jmp L_f34_b3507
L_f34_b3506:
    cmpq $9, %rsi
    sete %al
    movzbq %al, %rdx
    movq %rdx, %r12
L_f34_b3507:
    movl $1, %r10d
    testq %r12, %r12
    je L_f34_b3508
    movq %r10, %rdx
    jmp L_f34_b3509
L_f34_b3508:
    cmpq $10, %rsi
    sete %al
    movzbq %al, %r12
    movq %r12, %rdx
L_f34_b3509:
    movl $1, %r10d
    testq %rdx, %rdx
    je L_f34_b3510
    movq %r10, %r12
    jmp L_f34_b3511
L_f34_b3510:
    cmpq $13, %rsi
    sete %al
    movzbq %al, %rdx
    movq %rdx, %r12
L_f34_b3511:
    movq %r12, %r9
L_f34_b3513:
    testq %r9, %r9
    je L_f34_b3503
    jmp L_f34_b3502
L_f34_b3519:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f34_b3525
L_f34_b3520:
    testq %r14, %r14
    ja L_f34_b3522
L_f34_b3523:
L_f34_b3524:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f34_b3525
L_f34_b3514:
    movq $0, (%rbx)
    leaq 8(%rbx), %r10
    movq $0, (%r10)
    leaq 16(%rbx), %r10
    movq $0, (%r10)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f34_b3515:
    movq (%r8), %r9
    movq %r9, %r12
    addq %r11, %r12
    leaq -120(%rbp), %r13
    movq %rdi, %r14
    subq %r11, %r14
    leaq -176(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -200(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -200(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f34_b3520
    jmp L_f34_b3519
L_f34_b3522:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f34_b3524
L_f34_b3525:
    leaq -200(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %rbx, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_parse_i64
.p2align 4
won___won_mod_std_strings_string__string_parse_i64:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f35_b207:
    movq $0, -32(%rbp)
    movq (%r8), %r10
    movq 8(%r8), %r11
    leaq -32(%rbp), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_parse_i64
    movq %rax, %r8
    testq %r8, %r8
    je L_f35_b209
L_f35_b208:
    movq -32(%rbp), %r9
    movq $1, (%rbx)
    movq %r9, 8(%rbx)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f35_b209:
    movq $0, (%rbx)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_strings_string__string_free
.p2align 4
won___won_mod_std_strings_string__string_free:
    pushq %rbx
    movq %rdi, %rbx
L_f36_b211:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jbe L_f36_b213
L_f36_b212:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %rbx
    movq $0, (%rbx)
    jmp L_f36_b214
L_f36_b213:
L_f36_b214:
    xorl %eax, %eax
    popq %rbx
    ret

.globl won___won_mod_std_fs_fs__is_file
.p2align 4
won___won_mod_std_fs_fs__is_file:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    movq %rdi, %r8
L_f38_b216:
    leaq -16(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -16(%rbp), %r10
    leaq -16(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_fs_is_file
    movq %rax, %r8
    movq %r8, %rax
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_fs_fs__file_size
.p2align 4
won___won_mod_std_fs_fs__file_size:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    movq %rdi, %r8
L_f40_b218:
    leaq -16(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -16(%rbp), %r10
    leaq -16(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_fs_file_size
    movq %rax, %r8
    movq %r8, %rax
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_fs_fs__mkdir_all
.p2align 4
won___won_mod_std_fs_fs__mkdir_all:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    movq %rdi, %r8
L_f41_b219:
    leaq -16(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -16(%rbp), %r10
    leaq -16(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_mkdir_p
    movq %rax, %r8
    movslq %r8d, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    movq %r10, %rax
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_fs_fs__remove
.p2align 4
won___won_mod_std_fs_fs__remove:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp
    movq %rdi, %r8
L_f42_b220:
    leaq -16(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -16(%rbp), %r10
    leaq -16(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_fs_remove
    movq %rax, %r8
    movslq %r8d, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    movq %r10, %rax
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_fs_fs__write_string
.p2align 4
won___won_mod_std_fs_fs__write_string:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %rdi, %r8
    movq %rsi, %r9
L_f44_b222:
    leaq -32(%rbp), %r10
    movq %r10, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -48(%rbp), %r8
    movq %r8, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -32(%rbp), %r10
    leaq -32(%rbp), %r8
    movq 8(%r8), %r11
    movq -48(%rbp), %rbx
    leaq -48(%rbp), %r8
    movq 8(%r8), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %rbx, %rdx
    movq %r12, %rcx
    xorl %eax, %eax
    call won_rt_file_write
    movq %rax, %r8
    movslq %r8d, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    movq %r10, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_fs_fs__read_to_string
.p2align 4
won___won_mod_std_fs_fs__read_to_string:
    pushq %rbp
    movq %rsp, %rbp
    subq $288, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f46_b3557:
    leaq -56(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -64(%rbp), %r8
    movq $0, (%r8)
    movq -56(%rbp), %r10
    leaq -56(%rbp), %r8
    movq 8(%r8), %r11
    leaq -64(%rbp), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_file_read
    movq %rax, %r13
    testq %r13, %r13
    jne L_f46_b3559
L_f46_b3558:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %r9
    movq $0, (%r9)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f46_b3559:
    leaq -128(%rbp), %r12
    movq -64(%rbp), %r14
    leaq -200(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -224(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -224(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f46_b3564
L_f46_b3563:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f46_b3569
L_f46_b3564:
    testq %r14, %r14
    jbe L_f46_b3567
L_f46_b3566:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f46_b3568
L_f46_b3567:
L_f46_b3568:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f46_b3569:
    leaq -224(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -152(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    leaq -152(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_fs_fs__temp_path
.p2align 4
won___won_mod_std_fs_fs__temp_path:
    pushq %rbp
    movq %rsp, %rbp
    subq $288, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f48_b3659:
    leaq -56(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -64(%rbp), %r8
    movq $0, (%r8)
    movq -56(%rbp), %r10
    leaq -56(%rbp), %r8
    movq 8(%r8), %r11
    leaq -64(%rbp), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fs_temp_path
    movq %rax, %r13
    testq %r13, %r13
    jne L_f48_b3661
L_f48_b3660:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %r9
    movq $0, (%r9)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f48_b3661:
    leaq -128(%rbp), %r12
    movq -64(%rbp), %r14
    leaq -200(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -224(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -224(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f48_b3666
L_f48_b3665:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f48_b3671
L_f48_b3666:
    testq %r14, %r14
    jbe L_f48_b3669
L_f48_b3668:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f48_b3670
L_f48_b3669:
L_f48_b3670:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f48_b3671:
    leaq -224(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -152(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    leaq -152(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_env_env__env_get
.p2align 4
won___won_mod_std_env_env__env_get:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r10
    movq %rdx, %r11
L_f56_b252:
    leaq -40(%rbp), %r8
    movq $0, (%r8)
    leaq -40(%rbp), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_getenv
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r9
    leaq -80(%rbp), %r10
    movq %r8, (%r10)
    movq -40(%rbp), %r11
    movq %r11, 8(%r10)
    movq %r9, %rcx
    movb %cl, 16(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_env_env__env_free
.p2align 4
won___won_mod_std_env_env__env_free:
    pushq %rbx
    movq %rdi, %rbx
L_f58_b254:
    movzbq 16(%rbx), %r8
    testq %r8, %r8
    je L_f58_b256
L_f58_b255:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    movb $0, 16(%rbx)
    jmp L_f58_b257
L_f58_b256:
L_f58_b257:
    xorl %eax, %eax
    popq %rbx
    ret

.globl won___won_mod_std_io_stdio__read_line
.p2align 4
won___won_mod_std_io_stdio__read_line:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
    movq %rbx, -8(%rbp)
    movq %rdi, %rbx
L_f65_b264:
    leaq -16(%rbp), %r8
    movq $0, (%r8)
    leaq -16(%rbp), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_read_stdin_line
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r9
    leaq -56(%rbp), %r10
    movq %r8, (%r10)
    movq -16(%rbp), %r11
    movq %r11, 8(%r10)
    movq %r9, %rcx
    movb %cl, 16(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_io_stdio__free_line
.p2align 4
won___won_mod_std_io_stdio__free_line:
    pushq %rbx
    movq %rdi, %rbx
L_f66_b265:
    movzbq 16(%rbx), %r8
    testq %r8, %r8
    je L_f66_b267
L_f66_b266:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    movb $0, 16(%rbx)
    jmp L_f66_b268
L_f66_b267:
L_f66_b268:
    xorl %eax, %eax
    popq %rbx
    ret

.globl won___won_mod_std_collections_vec__bytebuf_push
.p2align 4
won___won_mod_std_collections_vec__bytebuf_push:
    pushq %rbp
    movq %rsp, %rbp
    subq $112, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, -112(%rbp)
L_f69_b3693:
    movq 8(%rbx), %r8
    movq 16(%rbx), %r9
    cmpq %r9, %r8
    jb L_f69_b3715
L_f69_b3694:
    movq 8(%rbx), %r9
    leaq 1(%r9), %r13
    movq 8(%rbx), %r8
    cmpq %r8, %r13
    jae L_f69_b3697
L_f69_b3696:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f69_b3714
L_f69_b3697:
    movq 16(%rbx), %r8
    cmpq %r8, %r13
    ja L_f69_b3700
L_f69_b3699:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f69_b3714
L_f69_b3700:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f69_b3703
L_f69_b3702:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f69_b3704
L_f69_b3703:
    movq %r8, %r11
L_f69_b3704:
    movabsq $9223372036854775807, %r14
    movq %r11, %r15
.p2align 5
L_f69_b3705:
    cmpq %r13, %r15
    jae L_f69_b3707
L_f69_b3706:
    cmpq %r14, %r15
    jbe L_f69_b3709
L_f69_b3708:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f69_b3714
L_f69_b3709:
    leaq (%r15,%r15,1), %r15
    jmp L_f69_b3705
L_f69_b3711:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f69_b3714
L_f69_b3712:
    movq %r12, (%rbx)
    movq %r15, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r9
L_f69_b3714:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f69_b3718
    jmp L_f69_b3717
L_f69_b3715:
.p2align 5
L_f69_b3716:
    movq (%rbx), %r8
    movq 8(%rbx), %r9
    movq -112(%rbp), %rcx
    movb %cl, (%r8,%r9,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f69_b3718:
    jmp L_f69_b3716
L_f69_b3707:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r15, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r12
    testq %r12, %r12
    jne L_f69_b3712
    jmp L_f69_b3711
L_f69_b3717:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_collections_vec__bytebuf_free
.p2align 4
won___won_mod_std_collections_vec__bytebuf_free:
    pushq %rbx
    movq %rdi, %rbx
L_f73_b314:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jbe L_f73_b316
L_f73_b315:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    jmp L_f73_b317
L_f73_b316:
L_f73_b317:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %rbx
    movq $0, (%rbx)
    xorl %eax, %eax
    popq %rbx
    ret

.globl won___won_mod_std_collections_vec__i64buf_new
.p2align 4
won___won_mod_std_collections_vec__i64buf_new:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
    movq %rdi, %r8
L_f74_b318:
    leaq -32(%rbp), %r9
    leaq -56(%rbp), %r10
    movq $0, (%r10)
    leaq 8(%r10), %rdi
    movq $0, (%rdi)
    leaq 16(%r10), %rdi
    movq $0, (%rdi)
    movq %r9, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq 24(%r9), %r11
    movq $0, (%r11)
    movq %r8, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    xorl %eax, %eax
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_collections_vec__i64buf_push
.p2align 4
won___won_mod_std_collections_vec__i64buf_push:
    pushq %rbp
    movq %rsp, %rbp
    subq $112, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, -112(%rbp)
L_f75_b3750:
    movq 8(%rbx), %r8
    addq $8, %r8
    movq 16(%rbx), %r9
    cmpq %r9, %r8
    jbe L_f75_b3772
L_f75_b3751:
    movq 8(%rbx), %r9
    leaq 8(%r9), %r13
    movq 8(%rbx), %r8
    cmpq %r8, %r13
    jae L_f75_b3754
L_f75_b3753:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f75_b3771
L_f75_b3754:
    movq 16(%rbx), %r8
    cmpq %r8, %r13
    ja L_f75_b3757
L_f75_b3756:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f75_b3771
L_f75_b3757:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f75_b3760
L_f75_b3759:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f75_b3761
L_f75_b3760:
    movq %r8, %r11
L_f75_b3761:
    movabsq $9223372036854775807, %r14
    movq %r11, %r15
.p2align 5
L_f75_b3762:
    cmpq %r13, %r15
    jae L_f75_b3764
L_f75_b3763:
    cmpq %r14, %r15
    jbe L_f75_b3766
L_f75_b3765:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f75_b3771
L_f75_b3766:
    leaq (%r15,%r15,1), %r15
    jmp L_f75_b3762
L_f75_b3768:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f75_b3771
L_f75_b3769:
    movq %r12, (%rbx)
    movq %r15, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r9
L_f75_b3771:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f75_b3775
    jmp L_f75_b3774
L_f75_b3772:
.p2align 5
L_f75_b3773:
    movq (%rbx), %r8
    movq 24(%rbx), %r9
    movq -112(%rbp), %rcx
    movq %rcx, (%r8,%r9,8)
    movq 8(%rbx), %r8
    addq $8, %r8
    movq %r8, 8(%rbx)
    movq 24(%rbx), %r8
    addq $1, %r8
    movq %r8, 24(%rbx)
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f75_b3775:
    jmp L_f75_b3773
L_f75_b3764:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r15, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r12
    testq %r12, %r12
    jne L_f75_b3769
    jmp L_f75_b3768
L_f75_b3774:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_collections_vec__i64buf_get
.p2align 4
won___won_mod_std_collections_vec__i64buf_get:
    subq $8, %rsp
    movq %rdi, %r8
    movq %rsi, %r9
L_f76_b326:
    movq 24(%r8), %r10
    cmpq %r10, %r9
    jb L_f76_b328
L_f76_b327:
    xorl %eax, %eax
    addq $8, %rsp
    ret
L_f76_b328:
    movq (%r8), %r10
    movq (%r10,%r9,8), %r8
    movq %r8, %rax
    addq $8, %rsp
    ret

.globl won___won_mod_std_collections_vec__i64buf_set
.p2align 4
won___won_mod_std_collections_vec__i64buf_set:
    subq $8, %rsp
    movq %rdi, %r8
    movq %rsi, %r9
    movq %rdx, %r10
L_f77_b330:
    movq 24(%r8), %r11
    cmpq %r11, %r9
    jb L_f77_b332
L_f77_b331:
    xorl %eax, %eax
    addq $8, %rsp
    ret
L_f77_b332:
    movq (%r8), %r11
    movq %r10, (%r11,%r9,8)
    xorl %eax, %eax
    addq $8, %rsp
    ret

.globl won___won_mod_std_collections_vec__i64buf_free
.p2align 4
won___won_mod_std_collections_vec__i64buf_free:
    pushq %rbx
    movq %rdi, %rbx
L_f84_b3801:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jbe L_f84_b3804
L_f84_b3803:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    jmp L_f84_b3805
L_f84_b3804:
L_f84_b3805:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %r9
    movq $0, (%r9)
    leaq 24(%rbx), %rbx
    movq $0, (%rbx)
    xorl %eax, %eax
    popq %rbx
    ret

.globl won___won_mod_std_crypto_sha256__sha256_k_table
.p2align 4
won___won_mod_std_crypto_sha256__sha256_k_table:
    pushq %rbp
    movq %rsp, %rbp
    subq $464, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -424(%rbp)
L_f89_b3987:
    leaq -72(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq 24(%r8), %r10
    movq $0, (%r10)
    leaq -104(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -104(%rbp), %r12
    movq 8(%r12), %r8
    addq $8, %r8
    movq 16(%r12), %r9
    cmpq %r9, %r8
    jbe L_f89_b4012
L_f89_b3991:
    movq 8(%r12), %r9
    leaq 8(%r9), %r14
    movq 8(%r12), %r8
    cmpq %r8, %r14
    jae L_f89_b3994
L_f89_b3993:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4011
L_f89_b3994:
    movq 16(%r12), %r8
    cmpq %r8, %r14
    ja L_f89_b3997
L_f89_b3996:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f89_b4011
L_f89_b3997:
    movq 16(%r12), %r8
    testq %r8, %r8
    jne L_f89_b4000
L_f89_b3999:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f89_b4001
L_f89_b4000:
    movq %r8, %r11
L_f89_b4001:
    movabsq $9223372036854775807, %r15
    movq %r11, %rbx
.p2align 5
L_f89_b4002:
    cmpq %r14, %rbx
    jae L_f89_b4004
L_f89_b4003:
    cmpq %r15, %rbx
    jbe L_f89_b4006
L_f89_b4005:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4011
L_f89_b4006:
    leaq (%rbx,%rbx,1), %rbx
    jmp L_f89_b4002
L_f89_b4008:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4011
L_f89_b4009:
    movq %r13, (%r12)
    movq %rbx, 16(%r12)
    movl $1, %r8d
    movq %r8, %r9
L_f89_b4011:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f89_b4015
    jmp L_f89_b4014
L_f89_b4012:
.p2align 5
L_f89_b4013:
    movq (%r12), %r9
    movq 24(%r12), %r10
    movq $1116352408, (%r9,%r10,8)
    movq 8(%r12), %r9
    addq $8, %r9
    movq %r9, 8(%r12)
    movq 24(%r12), %r9
    addq $1, %r9
    movq %r9, 24(%r12)
    movl $1, %r9d
    movq %r9, %r8
    jmp L_f89_b4017
L_f89_b4014:
    xorl %r9d, %r9d
    movq %r9, %r8
    jmp L_f89_b4017
L_f89_b4015:
    jmp L_f89_b4013
L_f89_b4017:
    leaq -104(%rbp), %rbx
    movq 8(%rbx), %r8
    addq $8, %r8
    movq 16(%rbx), %r9
    cmpq %r9, %r8
    jbe L_f89_b4040
L_f89_b4019:
    movq 8(%rbx), %r9
    leaq 8(%r9), %r13
    movq 8(%rbx), %r8
    cmpq %r8, %r13
    jae L_f89_b4022
L_f89_b4021:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4039
L_f89_b4022:
    movq 16(%rbx), %r8
    cmpq %r8, %r13
    ja L_f89_b4025
L_f89_b4024:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f89_b4039
L_f89_b4025:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f89_b4028
L_f89_b4027:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f89_b4029
L_f89_b4028:
    movq %r8, %r11
L_f89_b4029:
    movabsq $9223372036854775807, %r14
    movq %r11, %r15
.p2align 5
L_f89_b4030:
    cmpq %r13, %r15
    jae L_f89_b4032
L_f89_b4031:
    cmpq %r14, %r15
    jbe L_f89_b4034
L_f89_b4033:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4039
L_f89_b4034:
    leaq (%r15,%r15,1), %r15
    jmp L_f89_b4030
L_f89_b4036:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4039
L_f89_b4037:
    movq %r12, (%rbx)
    movq %r15, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r9
L_f89_b4039:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f89_b4043
    jmp L_f89_b4042
L_f89_b4040:
.p2align 5
L_f89_b4041:
    movq (%rbx), %r9
    movq 24(%rbx), %r10
    movq $1899447441, (%r9,%r10,8)
    movq 8(%rbx), %r9
    addq $8, %r9
    movq %r9, 8(%rbx)
    movq 24(%rbx), %r9
    addq $1, %r9
    movq %r9, 24(%rbx)
    movl $1, %r9d
    movq %r9, %r8
    jmp L_f89_b4045
L_f89_b4042:
    xorl %r9d, %r9d
    movq %r9, %r8
    jmp L_f89_b4045
L_f89_b4043:
    jmp L_f89_b4041
L_f89_b4045:
    leaq -104(%rbp), %rbx
    movabsq $3049323471, %rax
    movq %rax, -448(%rbp)
    movq 8(%rbx), %r8
    addq $8, %r8
    movq 16(%rbx), %r9
    cmpq %r9, %r8
    jbe L_f89_b4068
L_f89_b4047:
    movq 8(%rbx), %r9
    leaq 8(%r9), %r13
    movq 8(%rbx), %r8
    cmpq %r8, %r13
    jae L_f89_b4050
L_f89_b4049:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4067
L_f89_b4050:
    movq 16(%rbx), %r8
    cmpq %r8, %r13
    ja L_f89_b4053
L_f89_b4052:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f89_b4067
L_f89_b4053:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f89_b4056
L_f89_b4055:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f89_b4057
L_f89_b4056:
    movq %r8, %r11
L_f89_b4057:
    movabsq $9223372036854775807, %r14
    movq %r11, %r15
.p2align 5
L_f89_b4058:
    cmpq %r13, %r15
    jae L_f89_b4060
L_f89_b4059:
    cmpq %r14, %r15
    jbe L_f89_b4062
L_f89_b4061:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4067
L_f89_b4062:
    leaq (%r15,%r15,1), %r15
    jmp L_f89_b4058
L_f89_b4064:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4067
L_f89_b4065:
    movq %r12, (%rbx)
    movq %r15, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r9
L_f89_b4067:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f89_b4071
    jmp L_f89_b4070
L_f89_b4068:
.p2align 5
L_f89_b4069:
    movq (%rbx), %r9
    movq 24(%rbx), %r10
    movq -448(%rbp), %rcx
    movq %rcx, (%r9,%r10,8)
    movq 8(%rbx), %r9
    addq $8, %r9
    movq %r9, 8(%rbx)
    movq 24(%rbx), %r9
    addq $1, %r9
    movq %r9, 24(%rbx)
    movl $1, %r9d
    movq %r9, %r8
    jmp L_f89_b4073
L_f89_b4070:
    xorl %r9d, %r9d
    movq %r9, %r8
    jmp L_f89_b4073
L_f89_b4071:
    jmp L_f89_b4069
L_f89_b4073:
    leaq -104(%rbp), %rbx
    movabsq $3921009573, %rax
    movq %rax, -456(%rbp)
    movq 8(%rbx), %r8
    addq $8, %r8
    movq 16(%rbx), %r9
    cmpq %r9, %r8
    jbe L_f89_b4096
L_f89_b4075:
    movq 8(%rbx), %r9
    leaq 8(%r9), %r13
    movq 8(%rbx), %r8
    cmpq %r8, %r13
    jae L_f89_b4078
L_f89_b4077:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4095
L_f89_b4078:
    movq 16(%rbx), %r8
    cmpq %r8, %r13
    ja L_f89_b4081
L_f89_b4080:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f89_b4095
L_f89_b4081:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f89_b4084
L_f89_b4083:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f89_b4085
L_f89_b4084:
    movq %r8, %r11
L_f89_b4085:
    movabsq $9223372036854775807, %r14
    movq %r11, %r15
.p2align 5
L_f89_b4086:
    cmpq %r13, %r15
    jae L_f89_b4088
L_f89_b4087:
    cmpq %r14, %r15
    jbe L_f89_b4090
L_f89_b4089:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4095
L_f89_b4090:
    leaq (%r15,%r15,1), %r15
    jmp L_f89_b4086
L_f89_b4092:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f89_b4095
L_f89_b4093:
    movq %r12, (%rbx)
    movq %r15, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r9
L_f89_b4095:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f89_b4099
    jmp L_f89_b4098
L_f89_b4096:
.p2align 5
L_f89_b4097:
    movq (%rbx), %r9
    movq 24(%rbx), %r10
    movq -456(%rbp), %rcx
    movq %rcx, (%r9,%r10,8)
    movq 8(%rbx), %r9
    addq $8, %r9
    movq %r9, 8(%rbx)
    movq 24(%rbx), %r9
    addq $1, %r9
    movq %r9, 24(%rbx)
    movl $1, %r9d
    movq %r9, %r8
    jmp L_f89_b4101
L_f89_b4098:
    xorl %r9d, %r9d
    movq %r9, %r8
    jmp L_f89_b4101
L_f89_b4099:
    jmp L_f89_b4097
L_f89_b4004:
    movq (%r12), %r10
    movq %r10, %rdi
    movq %rbx, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r13
    testq %r13, %r13
    jne L_f89_b4009
    jmp L_f89_b4008
L_f89_b4032:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r15, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r12
    testq %r12, %r12
    jne L_f89_b4037
    jmp L_f89_b4036
L_f89_b4060:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r15, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r12
    testq %r12, %r12
    jne L_f89_b4065
    jmp L_f89_b4064
L_f89_b4088:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r15, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r12
    testq %r12, %r12
    jne L_f89_b4093
    jmp L_f89_b4092
L_f89_b4101:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $961987163, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1508970993, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2453635748, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2870763221, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3624381080, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $310598401, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $607225278, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1426881987, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1925078388, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2162078206, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2614888103, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3248222580, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3835390401, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $4022224774, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $264347078, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $604807628, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $770255983, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1249150122, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1555081692, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1996064986, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2554220882, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2821834349, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2952996808, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3210313671, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3336571891, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3584528711, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $113926993, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $338241895, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $666307205, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $773529912, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1294757372, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1396182291, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1695183700, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1986661051, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2177026350, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2456956037, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2730485921, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2820302411, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3259730800, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3345764771, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3516065817, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3600352804, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $4094571909, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $275423344, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $430227734, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $506948616, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $659060556, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $883997877, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $958139571, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1322822218, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1537002063, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1747873779, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $1955562222, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $2024104815, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2227730452, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2361852424, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2428436474, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $2756734187, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3204031479, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movabsq $3329325298, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    leaq -104(%rbp), %r8
    movq -424(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_crypto_sha256__emit_hex_u32
.p2align 4
won___won_mod_std_crypto_sha256__emit_hex_u32:
    pushq %rbp
    movq %rsp, %rbp
    subq $224, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, -192(%rbp)
L_f90_b4102:
    leaq -72(%rbp), %r8
    leaq L_str_3(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $16, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -88(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -88(%rbp), %rax
    movq %rax, -200(%rbp)
    movl $28, %r8d
    movabsq $9223372036854775807, %r14
    movq %r8, %r15
.p2align 5
L_f90_b4103:
    testq %r15, %r15
    jl L_f90_b4133
L_f90_b4104:
    movq %r15, %r8
    movq -192(%rbp), %rax
    movq %r8, %rcx
    shrq %cl, %rax
    movq %rax, %r9
    andq $15, %r9
    movq -200(%rbp), %r8
    addq %r9, %r8
    movzbq (%r8), %rax
    movq %rax, -208(%rbp)
    movq 8(%rbx), %r8
    movq 16(%rbx), %r9
    cmpq %r9, %r8
    jb L_f90_b4127
L_f90_b4106:
    movq 8(%rbx), %r9
    leaq 1(%r9), %r13
    movq 8(%rbx), %r8
    cmpq %r8, %r13
    jae L_f90_b4109
L_f90_b4108:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f90_b4126
L_f90_b4109:
    movq 16(%rbx), %r8
    cmpq %r8, %r13
    ja L_f90_b4112
L_f90_b4111:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f90_b4126
L_f90_b4112:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f90_b4115
L_f90_b4114:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f90_b4116
L_f90_b4115:
    movq %r8, %r11
L_f90_b4116:
    movq %r11, %r12
.p2align 5
L_f90_b4117:
    cmpq %r13, %r12
    jae L_f90_b4119
L_f90_b4118:
    cmpq %r14, %r12
    jbe L_f90_b4121
L_f90_b4120:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f90_b4126
L_f90_b4121:
    leaq (%r12,%r12,1), %r12
    jmp L_f90_b4117
L_f90_b4123:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f90_b4126
L_f90_b4124:
    movq -216(%rbp), %rcx
    movq %rcx, (%rbx)
    movq %r12, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r9
L_f90_b4126:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f90_b4130
    jmp L_f90_b4129
L_f90_b4127:
.p2align 5
L_f90_b4128:
    movq (%rbx), %r9
    movq 8(%rbx), %r10
    movq -208(%rbp), %rcx
    movb %cl, (%r9,%r10,1)
    movq 8(%rbx), %r9
    addq $1, %r9
    movq %r9, 8(%rbx)
    movl $1, %r9d
    movq %r9, %r8
    jmp L_f90_b4132
L_f90_b4129:
    xorl %r9d, %r9d
    movq %r9, %r8
    jmp L_f90_b4132
L_f90_b4130:
    jmp L_f90_b4128
L_f90_b4132:
    subq $4, %r15
    jmp L_f90_b4103
L_f90_b4119:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, -216(%rbp)
    movq -216(%rbp), %rax
    testq %rax, %rax
    jne L_f90_b4124
    jmp L_f90_b4123
L_f90_b4133:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won___won_mod_std_crypto_sha256__sha256_hex
.p2align 4
won___won_mod_std_crypto_sha256__sha256_hex:
    pushq %rbp
    movq %rsp, %rbp
    subq $1344, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -848(%rbp)
    movq %rsi, -920(%rbp)
    movq %rdx, -952(%rbp)
L_f91_b4274:
    movq $1779033703, -904(%rbp)
    movabsq $3144134277, %rax
    movq %rax, -912(%rbp)
    movq $1013904242, -896(%rbp)
    movabsq $2773480762, %rax
    movq %rax, -856(%rbp)
    movq $1359893119, -864(%rbp)
    movabsq $2600822924, %rax
    movq %rax, -872(%rbp)
    movq $528734635, -880(%rbp)
    movq $1541459225, -888(%rbp)
    leaq -144(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -168(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq -952(%rbp), %rax
    testq %rax, %rax
    jbe L_f91_b4307
L_f91_b4275:
    leaq -168(%rbp), %rbx
    movq -952(%rbp), %rax
    testq %rax, %rax
    jne L_f91_b4278
L_f91_b4277:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f91_b4306
L_f91_b4278:
    movq 16(%rbx), %r8
    movq 8(%rbx), %r10
    subq %r10, %r8
    movq -952(%rbp), %rax
    cmpq %r8, %rax
    jbe L_f91_b4301
L_f91_b4280:
    movq 8(%rbx), %r8
    movq %r8, %r14
    addq -952(%rbp), %r14
    movq 8(%rbx), %r8
    cmpq %r8, %r14
    jae L_f91_b4283
L_f91_b4282:
    xorl %r8d, %r8d
    movq %r8, %r10
    jmp L_f91_b4300
L_f91_b4283:
    movq 16(%rbx), %r8
    cmpq %r8, %r14
    ja L_f91_b4286
L_f91_b4285:
    movl $1, %r8d
    movq %r8, %r10
    jmp L_f91_b4300
L_f91_b4286:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f91_b4289
L_f91_b4288:
    movl $16, %r11d
    movq %r11, %rdi
    jmp L_f91_b4290
L_f91_b4289:
    movq %r8, %rdi
L_f91_b4290:
    movabsq $9223372036854775807, %r15
    movq %rdi, %r12
.p2align 5
L_f91_b4291:
    cmpq %r14, %r12
    jae L_f91_b4293
L_f91_b4292:
    cmpq %r15, %r12
    jbe L_f91_b4295
L_f91_b4294:
    xorl %r8d, %r8d
    movq %r8, %r10
    jmp L_f91_b4300
L_f91_b4295:
    leaq (%r12,%r12,1), %r12
    jmp L_f91_b4291
L_f91_b4297:
    xorl %r8d, %r8d
    movq %r8, %r10
    jmp L_f91_b4300
L_f91_b4298:
    movq -928(%rbp), %rcx
    movq %rcx, (%rbx)
    movq %r12, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r10
L_f91_b4300:
    testq %r10, %r10
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f91_b4304
    jmp L_f91_b4303
L_f91_b4301:
.p2align 5
L_f91_b4302:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -920(%rbp), %rsi
    movq -952(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq -952(%rbp), %r8
    movq %r8, 8(%rbx)
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f91_b4306
L_f91_b4303:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f91_b4306
L_f91_b4304:
    jmp L_f91_b4302
L_f91_b4306:
    jmp L_f91_b4308
L_f91_b4307:
L_f91_b4308:
    leaq -168(%rbp), %rbx
    movq $128, -936(%rbp)
    movq 8(%rbx), %r8
    movq 16(%rbx), %r9
    cmpq %r9, %r8
    jb L_f91_b4331
L_f91_b4310:
    movq 8(%rbx), %r9
    leaq 1(%r9), %r14
    movq 8(%rbx), %r8
    cmpq %r8, %r14
    jae L_f91_b4313
L_f91_b4312:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f91_b4330
L_f91_b4313:
    movq 16(%rbx), %r8
    cmpq %r8, %r14
    ja L_f91_b4316
L_f91_b4315:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f91_b4330
L_f91_b4316:
    movq 16(%rbx), %r8
    testq %r8, %r8
    jne L_f91_b4319
L_f91_b4318:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f91_b4320
L_f91_b4319:
    movq %r8, %r11
L_f91_b4320:
    movabsq $9223372036854775807, %r15
    movq %r11, %r12
.p2align 5
L_f91_b4321:
    cmpq %r14, %r12
    jae L_f91_b4323
L_f91_b4322:
    cmpq %r15, %r12
    jbe L_f91_b4325
L_f91_b4324:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f91_b4330
L_f91_b4325:
    leaq (%r12,%r12,1), %r12
    jmp L_f91_b4321
L_f91_b4327:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f91_b4330
L_f91_b4328:
    movq -944(%rbp), %rcx
    movq %rcx, (%rbx)
    movq %r12, 16(%rbx)
    movl $1, %r8d
    movq %r8, %r9
L_f91_b4330:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f91_b4334
    jmp L_f91_b4333
L_f91_b4331:
.p2align 5
L_f91_b4332:
    movq (%rbx), %r9
    movq 8(%rbx), %r10
    movq -936(%rbp), %rcx
    movb %cl, (%r9,%r10,1)
    movq 8(%rbx), %r9
    addq $1, %r9
    movq %r9, 8(%rbx)
    movl $1, %r9d
    movq %r9, %r8
    jmp L_f91_b4336
L_f91_b4333:
    xorl %r9d, %r9d
    movq %r9, %r8
    jmp L_f91_b4336
L_f91_b4334:
    jmp L_f91_b4332
L_f91_b4336:
    movabsq $9223372036854775807, %rbx
.p2align 5
L_f91_b4337:
    leaq -168(%rbp), %r8
    movq 8(%r8), %r9
    movl $64, %r8d
    movq %r9, %rax
    xorq %rdx, %rdx
    divq %r8
    movq %rdx, %r10
    cmpq $56, %r10
    je L_f91_b4367
L_f91_b4338:
    leaq -168(%rbp), %r12
    movq 8(%r12), %r8
    movq 16(%r12), %r9
    cmpq %r9, %r8
    jb L_f91_b4361
L_f91_b4340:
    movq 8(%r12), %r9
    leaq 1(%r9), %r15
    movq 8(%r12), %r8
    cmpq %r8, %r15
    jae L_f91_b4343
L_f91_b4342:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f91_b4360
L_f91_b4343:
    movq 16(%r12), %r8
    cmpq %r8, %r15
    ja L_f91_b4346
L_f91_b4345:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f91_b4360
L_f91_b4346:
    movq 16(%r12), %r8
    testq %r8, %r8
    jne L_f91_b4349
L_f91_b4348:
    movl $16, %r10d
    movq %r10, %r11
    jmp L_f91_b4350
L_f91_b4349:
    movq %r8, %r11
L_f91_b4350:
    movq %r11, %r13
.p2align 5
L_f91_b4351:
    cmpq %r15, %r13
    jae L_f91_b4353
L_f91_b4352:
    cmpq %rbx, %r13
    jbe L_f91_b4355
L_f91_b4354:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f91_b4360
L_f91_b4355:
    leaq (%r13,%r13,1), %r13
    jmp L_f91_b4351
L_f91_b4357:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f91_b4360
L_f91_b4358:
    movq %r14, (%r12)
    movq %r13, 16(%r12)
    movl $1, %r8d
    movq %r8, %r9
L_f91_b4360:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f91_b4364
    jmp L_f91_b4363
L_f91_b4361:
.p2align 5
L_f91_b4362:
    movq (%r12), %r9
    movq 8(%r12), %r10
    movb $0, (%r9,%r10,1)
    movq 8(%r12), %r9
    addq $1, %r9
    movq %r9, 8(%r12)
    movl $1, %r9d
    movq %r9, %r8
    jmp L_f91_b4366
L_f91_b4363:
    xorl %r9d, %r9d
    movq %r9, %r8
    jmp L_f91_b4366
L_f91_b4364:
    jmp L_f91_b4362
L_f91_b4366:
    jmp L_f91_b4337
L_f91_b4367:
    movl $8, %r8d
    movq -952(%rbp), %rbx
    imulq %r8, %rbx
    movl $56, %r8d
    movq %r8, %r12
.p2align 5
L_f91_b4368:
    testq %r12, %r12
    jl L_f91_b4370
L_f91_b4369:
    leaq -168(%rbp), %r10
    movq %r12, %r8
    movq %rbx, %rax
    movq %r8, %rcx
    shrq %cl, %rax
    movq %rax, %r9
    andq $255, %r9
    movzbq %r9b, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__bytebuf_push
    movq %rax, %r8
    subq $8, %r12
    jmp L_f91_b4368
L_f91_b4370:
    leaq -224(%rbp), %rbx
    movq %rbx, %rdi
    call won___won_mod_std_crypto_sha256__sha256_k_table
    leaq -256(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -288(%rbp), %rbx
    movq %rbx, %rdi
    call won___won_mod_std_collections_vec__i64buf_new
    leaq -320(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    xorl %r8d, %r8d
    movq %r8, %rbx
.p2align 5
L_f91_b4371:
    cmpq $64, %rbx
    jl L_f91_b4372
L_f91_b4373:
    movq -168(%rbp), %rbx
    xorl %r8d, %r8d
    movq %r8, -344(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1000(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1008(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1016(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1024(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -968(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -976(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -984(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -992(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1296(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1304(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1312(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1320(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1032(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1040(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1048(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1056(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1064(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1072(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1080(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1088(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1096(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1104(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1112(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1120(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1128(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1136(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1144(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1152(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1160(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1168(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1176(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1184(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1192(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1200(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1208(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1216(%rbp)
    movabsq $4294967295, %rax
    movq %rax, -1224(%rbp)
    movq -904(%rbp), %rax
    movq %rax, -1232(%rbp)
    movq -912(%rbp), %rax
    movq %rax, -1240(%rbp)
    movq -896(%rbp), %rax
    movq %rax, -1248(%rbp)
    movq -856(%rbp), %rax
    movq %rax, -1256(%rbp)
    movq -864(%rbp), %rax
    movq %rax, -1264(%rbp)
    movq -872(%rbp), %rax
    movq %rax, -1272(%rbp)
    movq -880(%rbp), %rax
    movq %rax, -1280(%rbp)
    movq -888(%rbp), %rax
    movq %rax, -1288(%rbp)
.p2align 5
L_f91_b4374:
    movq -344(%rbp), %r8
    leaq -168(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f91_b4376
L_f91_b4375:
    xorl %r8d, %r8d
    movq %r8, -352(%rbp)
.p2align 5
L_f91_b4377:
    movq -352(%rbp), %r8
    cmpq $16, %r8
    jb L_f91_b4378
L_f91_b4379:
.p2align 5
L_f91_b4380:
    movq -352(%rbp), %r8
    cmpq $64, %r8
    jb L_f91_b4381
L_f91_b4382:
    movq -1232(%rbp), %rax
    movq %rax, -456(%rbp)
    movq -1240(%rbp), %rax
    movq %rax, -464(%rbp)
    movq -1248(%rbp), %rax
    movq %rax, -472(%rbp)
    movq -1256(%rbp), %rax
    movq %rax, -480(%rbp)
    movq -1264(%rbp), %rax
    movq %rax, -488(%rbp)
    movq -1272(%rbp), %rax
    movq %rax, -496(%rbp)
    movq -1280(%rbp), %rax
    movq %rax, -504(%rbp)
    movq -1288(%rbp), %rax
    movq %rax, -512(%rbp)
    xorl %r8d, %r8d
    movq %r8, -520(%rbp)
.p2align 5
L_f91_b4383:
    movq -520(%rbp), %r8
    cmpq $64, %r8
    jb L_f91_b4384
L_f91_b4385:
    movq -456(%rbp), %r8
    movq -1232(%rbp), %r9
    addq %r8, %r9
    movq %r9, %r8
    andq -1000(%rbp), %r8
    movq -464(%rbp), %r9
    movq -1240(%rbp), %r10
    addq %r9, %r10
    movq %r10, %r9
    andq -1008(%rbp), %r9
    movq -472(%rbp), %r10
    movq -1248(%rbp), %r11
    addq %r10, %r11
    movq %r11, %r10
    andq -1016(%rbp), %r10
    movq -480(%rbp), %r11
    movq -1256(%rbp), %rdi
    addq %r11, %rdi
    movq %rdi, %r11
    andq -1024(%rbp), %r11
    movq -488(%rbp), %rdi
    movq -1264(%rbp), %rsi
    addq %rdi, %rsi
    movq %rsi, %rdi
    andq -968(%rbp), %rdi
    movq -496(%rbp), %rsi
    movq -1272(%rbp), %rdx
    addq %rsi, %rdx
    movq %rdx, %rsi
    andq -976(%rbp), %rsi
    movq -504(%rbp), %rdx
    movq -1280(%rbp), %r12
    addq %rdx, %r12
    movq %r12, %rdx
    andq -984(%rbp), %rdx
    movq -512(%rbp), %r12
    movq -1288(%rbp), %r13
    addq %r12, %r13
    movq %r13, %r12
    andq -992(%rbp), %r12
    movq -344(%rbp), %r13
    addq $64, %r13
    movq %r13, -344(%rbp)
    movq %r8, -1232(%rbp)
    movq %r9, -1240(%rbp)
    movq %r10, -1248(%rbp)
    movq %r11, -1256(%rbp)
    movq %rdi, -1264(%rbp)
    movq %rsi, -1272(%rbp)
    movq %rdx, -1280(%rbp)
    movq %r12, -1288(%rbp)
    jmp L_f91_b4374
L_f91_b4293:
    movq (%rbx), %r11
    movq %r11, %rdi
    movq %r12, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, -928(%rbp)
    movq -928(%rbp), %rax
    testq %rax, %rax
    jne L_f91_b4298
    jmp L_f91_b4297
L_f91_b4323:
    movq (%rbx), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, -944(%rbp)
    movq -944(%rbp), %rax
    testq %rax, %rax
    jne L_f91_b4328
    jmp L_f91_b4327
L_f91_b4353:
    movq (%r12), %r10
    movq %r10, %rdi
    movq %r13, %rsi
    xorl %eax, %eax
    call won_rt_realloc
    movq %rax, %r14
    testq %r14, %r14
    jne L_f91_b4358
    jmp L_f91_b4357
L_f91_b4372:
    leaq -320(%rbp), %r10
    movq %r10, %rdi
    xorl %esi, %esi
    call won___won_mod_std_collections_vec__i64buf_push
    movq %rax, %r8
    addq $1, %rbx
    jmp L_f91_b4371
L_f91_b4376:
    leaq -320(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_collections_vec__i64buf_free
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_collections_vec__i64buf_free
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_collections_vec__bytebuf_free
    leaq -608(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -632(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1232(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1240(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1248(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1256(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1264(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1272(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1280(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    movq -1288(%rbp), %rsi
    call won___won_mod_std_crypto_sha256__emit_hex_u32
    leaq -632(%rbp), %r8
    movq -848(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f91_b4378:
    movq -344(%rbp), %r8
    movq -352(%rbp), %r12
    movq %r12, %r10
    shlq $2, %r10
    movq %r8, %r9
    addq %r10, %r9
    movzbq (%rbx,%r9,1), %r9
    movq %r12, %r11
    shlq $2, %r11
    movq %r8, %r10
    addq %r11, %r10
    addq $1, %r10
    movzbq (%rbx,%r10,1), %r10
    movq %r12, %rdi
    shlq $2, %rdi
    movq %r8, %r11
    addq %rdi, %r11
    addq $2, %r11
    movzbq (%rbx,%r11,1), %r11
    movq %r12, %rsi
    shlq $2, %rsi
    addq %rsi, %r8
    addq $3, %r8
    movzbq (%rbx,%r8,1), %r8
    movq %r9, %rsi
    shlq $24, %rsi
    movq %r10, %rdi
    shlq $16, %rdi
    orq %rdi, %rsi
    movq %r11, %r10
    shlq $8, %r10
    orq %r10, %rsi
    orq %r8, %rsi
    leaq -320(%rbp), %r10
    movq %rsi, %r11
    movq %r10, %rdi
    movq %r12, %rsi
    movq %r11, %rdx
    call won___won_mod_std_collections_vec__i64buf_set
    addq $1, %r12
    movq %r12, -352(%rbp)
    jmp L_f91_b4377
L_f91_b4381:
    leaq -320(%rbp), %r10
    movq -352(%rbp), %r12
    leaq -15(%r12), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_get
    movq %rax, %r8
    movq %r8, %r13
    leaq -320(%rbp), %r10
    leaq -2(%r12), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_get
    movq %rax, %r8
    movq %r13, %r10
    andq -1144(%rbp), %r10
    movq %r10, %r11
    shrq $7, %r11
    movq %r10, %rdi
    shlq $25, %rdi
    orq %rdi, %r11
    andq -1152(%rbp), %r11
    movq %r13, %r10
    andq -1160(%rbp), %r10
    movq %r10, %rdi
    shrq $18, %rdi
    movq %r10, %rsi
    shlq $14, %rsi
    orq %rsi, %rdi
    andq -1168(%rbp), %rdi
    xorq %rdi, %r11
    andq -1176(%rbp), %r13
    movq %r13, %r10
    shrq $3, %r10
    movq %r11, %r13
    xorq %r10, %r13
    movq %r8, %r10
    andq -1184(%rbp), %r10
    movq %r10, %r11
    shrq $17, %r11
    movq %r10, %rdi
    shlq $15, %rdi
    orq %rdi, %r11
    andq -1192(%rbp), %r11
    movq %r8, %r10
    andq -1200(%rbp), %r10
    movq %r10, %rdi
    shrq $19, %rdi
    movq %r10, %rsi
    shlq $13, %rsi
    orq %rsi, %rdi
    andq -1208(%rbp), %rdi
    xorq %rdi, %r11
    andq -1216(%rbp), %r8
    movq %r8, %r10
    shrq $10, %r10
    movq %r11, %r14
    xorq %r10, %r14
    leaq -320(%rbp), %r10
    leaq -16(%r12), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_get
    movq %rax, %r8
    movq %r8, %r15
    leaq -320(%rbp), %r10
    leaq -7(%r12), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_collections_vec__i64buf_get
    movq %rax, %r8
    addq %r13, %r15
    addq %r8, %r15
    addq %r14, %r15
    andq -1224(%rbp), %r15
    leaq -320(%rbp), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    movq %r15, %rdx
    call won___won_mod_std_collections_vec__i64buf_set
    addq $1, %r12
    movq %r12, -352(%rbp)
    jmp L_f91_b4380
L_f91_b4384:
    movq -488(%rbp), %r12
    movq %r12, %r9
    andq -1296(%rbp), %r9
    movq %r9, %r10
    shrq $6, %r10
    movq %r9, %r11
    shlq $26, %r11
    orq %r11, %r10
    andq -1304(%rbp), %r10
    movq %r12, %r9
    andq -1312(%rbp), %r9
    movq %r9, %r11
    shrq $11, %r11
    movq %r9, %rdi
    shlq $21, %rdi
    orq %rdi, %r11
    andq -1320(%rbp), %r11
    xorq %r11, %r10
    movq %r12, %r9
    andq -1032(%rbp), %r9
    movq %r9, %r11
    shrq $25, %r11
    movq %r9, %rdi
    shlq $7, %rdi
    orq %rdi, %r11
    andq -1040(%rbp), %r11
    movq %r10, %rax
    xorq %r11, %rax
    movq %rax, -1336(%rbp)
    movq -496(%rbp), %r14
    movq %r12, %r8
    andq %r14, %r8
    movq %r12, %r9
    xorq -1048(%rbp), %r9
    andq -1056(%rbp), %r9
    movq -504(%rbp), %r15
    andq %r15, %r9
    movq %r8, %rax
    xorq %r9, %rax
    movq %rax, -1328(%rbp)
    leaq -256(%rbp), %r10
    movq -520(%rbp), %r13
    movq %r10, %rdi
    movq %r13, %rsi
    call won___won_mod_std_collections_vec__i64buf_get
    movq %rax, %r8
    movq %r8, %rax
    movq %rax, -1344(%rbp)
    leaq -320(%rbp), %r10
    movq %r10, %rdi
    movq %r13, %rsi
    call won___won_mod_std_collections_vec__i64buf_get
    movq %rax, %r8
    movq -512(%rbp), %r9
    addq -1336(%rbp), %r9
    addq -1328(%rbp), %r9
    addq -1344(%rbp), %r9
    addq %r8, %r9
    andq -1064(%rbp), %r9
    movq -456(%rbp), %r8
    movq %r8, %r11
    andq -1072(%rbp), %r11
    movq %r11, %rdi
    shrq $2, %rdi
    movq %r11, %rsi
    shlq $30, %rsi
    orq %rsi, %rdi
    andq -1080(%rbp), %rdi
    movq %r8, %r11
    andq -1088(%rbp), %r11
    movq %r11, %rsi
    shrq $13, %rsi
    movq %r11, %rdx
    shlq $19, %rdx
    orq %rdx, %rsi
    andq -1096(%rbp), %rsi
    xorq %rsi, %rdi
    movq %r8, %r11
    andq -1104(%rbp), %r11
    movq %r11, %rsi
    shrq $22, %rsi
    movq %r11, %rdx
    shlq $10, %rdx
    orq %rdx, %rsi
    andq -1112(%rbp), %rsi
    xorq %rsi, %rdi
    movq -464(%rbp), %r10
    movq %r8, %r11
    andq %r10, %r11
    movq -472(%rbp), %rsi
    movq %r8, %rdx
    andq %rsi, %rdx
    xorq %rdx, %r11
    movq %r10, %rdx
    andq %rsi, %rdx
    xorq %rdx, %r11
    addq %r11, %rdi
    andq -1120(%rbp), %rdi
    movq %r15, -512(%rbp)
    movq %r14, -504(%rbp)
    movq %r12, -496(%rbp)
    movq -480(%rbp), %r11
    addq %r9, %r11
    andq -1128(%rbp), %r11
    movq %r11, -488(%rbp)
    movq %rsi, -480(%rbp)
    movq %r10, -472(%rbp)
    movq %r8, -464(%rbp)
    addq %rdi, %r9
    andq -1136(%rbp), %r9
    movq %r9, -456(%rbp)
    addq $1, %r13
    movq %r13, -520(%rbp)
    jmp L_f91_b4383

.globl won___won_mod_std_crypto_sha256__sha256_str
.p2align 4
won___won_mod_std_crypto_sha256__sha256_str:
    pushq %rbp
    movq %rsp, %rbp
    subq $304, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f92_b4431:
    leaq -56(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -80(%rbp), %r12
    movq -56(%rbp), %r10
    leaq -56(%rbp), %r8
    movq 8(%r8), %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_crypto_sha256__sha256_hex
    leaq -104(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r12
    movq -104(%rbp), %r13
    leaq -104(%rbp), %r8
    movq 8(%r8), %r14
    leaq -200(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -224(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -224(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f92_b4435
L_f92_b4434:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f92_b4440
L_f92_b4435:
    testq %r14, %r14
    jbe L_f92_b4438
L_f92_b4437:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f92_b4439
L_f92_b4438:
L_f92_b4439:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f92_b4440:
    leaq -224(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -152(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %r12
    movq 16(%r12), %r8
    testq %r8, %r8
    jbe L_f92_b4451
L_f92_b4450:
    movq (%r12), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    jmp L_f92_b4452
L_f92_b4451:
L_f92_b4452:
    movq $0, (%r12)
    leaq 8(%r12), %r9
    movq $0, (%r9)
    leaq 16(%r12), %r12
    movq $0, (%r12)
    leaq -152(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_exec_cmd
.p2align 4
won_exec_cmd:
    pushq %rbp
    movq %rsp, %rbp
    subq $224, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -224(%rbp)
    movq %rsi, %r8
    movq %rdx, %r9
L_f93_b4461:
    leaq -56(%rbp), %r10
    movq %r10, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -72(%rbp), %r8
    movq $0, (%r8)
    leaq -80(%rbp), %r8
    movq $1, (%r8)
    movq -56(%rbp), %r10
    leaq -56(%rbp), %r8
    movq 8(%r8), %r11
    movq (%r9), %r12
    movq 8(%r9), %r13
    leaq -72(%rbp), %r14
    leaq -80(%rbp), %r15
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    movq %r13, %rcx
    movq %r14, %r8
    movq %r15, %r9
    xorl %eax, %eax
    call won_rt_exec
    movq %rax, %rbx
    leaq -120(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    movq -80(%rbp), %r10
    movq %r10, 24(%r8)
    leaq -176(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    testq %rbx, %rbx
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f93_b4471
L_f93_b4462:
    leaq -176(%rbp), %r12
    movq -72(%rbp), %r13
    movq %r12, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f93_b4465
L_f93_b4464:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f93_b4470
L_f93_b4465:
    testq %r13, %r13
    jbe L_f93_b4468
L_f93_b4467:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %rbx, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r13, %r8
    movq %r8, 8(%r12)
    jmp L_f93_b4469
L_f93_b4468:
L_f93_b4469:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f93_b4470:
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    jmp L_f93_b4472
L_f93_b4471:
L_f93_b4472:
    leaq -176(%rbp), %r8
    movq -224(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_arg_str
.p2align 4
won_arg_str:
    pushq %rbp
    movq %rsp, %rbp
    subq $160, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r12
L_f94_b4514:
    leaq -64(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -88(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movslq %r12d, %r13
    testq %r13, %r13
    setl %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f94_b4515
    movq %r8, %r10
    jmp L_f94_b4516
L_f94_b4515:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movslq %r8d, %r8
    cmpq %r8, %r13
    setge %al
    movzbq %al, %r9
    movq %r9, %r10
L_f94_b4516:
    testq %r10, %r10
    je L_f94_b4518
L_f94_b4517:
    leaq -88(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret
L_f94_b4518:
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r14
    leaq -88(%rbp), %r12
    movq %r12, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f94_b4522
L_f94_b4521:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f94_b4527
L_f94_b4522:
    testq %r14, %r14
    jbe L_f94_b4525
L_f94_b4524:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r14, %r8
    movq %r8, 8(%r12)
    jmp L_f94_b4526
L_f94_b4525:
L_f94_b4526:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f94_b4527:
    leaq -88(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_push_arg
.p2align 4
won_push_arg:
    pushq %rbp
    movq %rsp, %rbp
    subq $128, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f95_b4551:
    leaq -48(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 8(%rbx), %r8
    testq %r8, %r8
    jbe L_f95_b4558
L_f95_b4552:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f95_b4555
L_f95_b4554:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f95_b4557
L_f95_b4555:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f95_b4557:
    jmp L_f95_b4559
L_f95_b4558:
L_f95_b4559:
    leaq -48(%rbp), %r8
    leaq -88(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -88(%rbp), %r12
    leaq -88(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f95_b4563
L_f95_b4562:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f95_b4568
L_f95_b4563:
    testq %r13, %r13
    jbe L_f95_b4566
L_f95_b4565:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f95_b4567
L_f95_b4566:
L_f95_b4567:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f95_b4568:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_push_arg_s
.p2align 4
won_push_arg_s:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    subq $8, %rsp
    movq %rdi, %rbx
    movq %rsi, %r12
L_f96_b4579:
    movq 8(%rbx), %r8
    testq %r8, %r8
    jbe L_f96_b4586
L_f96_b4580:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f96_b4583
L_f96_b4582:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f96_b4585
L_f96_b4583:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f96_b4585:
    jmp L_f96_b4587
L_f96_b4586:
L_f96_b4587:
    movq (%r12), %r13
    movq 8(%r12), %r14
    movq %rbx, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f96_b4590
L_f96_b4589:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f96_b4595
L_f96_b4590:
    testq %r14, %r14
    jbe L_f96_b4593
L_f96_b4592:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r14, %r8
    movq %r8, 8(%rbx)
    jmp L_f96_b4594
L_f96_b4593:
L_f96_b4594:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f96_b4595:
    xorl %eax, %eax
    addq $8, %rsp
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

.globl won_json_escape_into
.p2align 4
won_json_escape_into:
    pushq %rbp
    movq %rsp, %rbp
    subq $496, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, -464(%rbp)
L_f97_b4841:
    xorl %r8d, %r8d
    movq %r8, %r13
.p2align 5
L_f97_b4842:
    movq -464(%rbp), %rax
    movq 8(%rax), %r8
    cmpq %r8, %r13
    jae L_f97_b4844
L_f97_b4843:
    movq -464(%rbp), %rax
    movq (%rax), %r8
    movzbq (%r8,%r13,1), %r14
    movzbq %r14b, %r15
    cmpq $34, %r15
    jne L_f97_b4856
    jmp L_f97_b4845
L_f97_b4848:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f97_b4854
L_f97_b4849:
    testq %r12, %r12
    ja L_f97_b4851
L_f97_b4852:
L_f97_b4853:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f97_b4854:
    jmp L_f97_b4857
L_f97_b4856:
    cmpq $92, %r15
    jne L_f97_b4869
    jmp L_f97_b4858
.p2align 5
L_f97_b4857:
    addq $1, %r13
    jmp L_f97_b4842
L_f97_b4861:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f97_b4867
L_f97_b4862:
    testq %r12, %r12
    ja L_f97_b4864
L_f97_b4865:
L_f97_b4866:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f97_b4867:
    jmp L_f97_b4870
L_f97_b4869:
    cmpq $10, %r15
    jne L_f97_b4882
    jmp L_f97_b4871
.p2align 5
L_f97_b4870:
    jmp L_f97_b4857
L_f97_b4874:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f97_b4880
L_f97_b4875:
    testq %r12, %r12
    ja L_f97_b4877
L_f97_b4878:
L_f97_b4879:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f97_b4880:
    jmp L_f97_b4883
L_f97_b4882:
    cmpq $13, %r15
    jne L_f97_b4895
    jmp L_f97_b4884
.p2align 5
L_f97_b4883:
    jmp L_f97_b4870
L_f97_b4887:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f97_b4893
L_f97_b4888:
    testq %r12, %r12
    ja L_f97_b4890
L_f97_b4891:
L_f97_b4892:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f97_b4893:
    jmp L_f97_b4896
L_f97_b4895:
    cmpq $9, %r15
    jne L_f97_b4908
    jmp L_f97_b4897
.p2align 5
L_f97_b4896:
    jmp L_f97_b4883
L_f97_b4897:
    leaq -152(%rbp), %r8
    leaq L_str_8(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $2, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -400(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -400(%rbp), %rax
    movq %rax, -496(%rbp)
    leaq -400(%rbp), %r8
    movq 8(%r8), %r12
    movq %rbx, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f97_b4901
L_f97_b4900:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f97_b4906
L_f97_b4901:
    testq %r12, %r12
    ja L_f97_b4903
L_f97_b4904:
L_f97_b4905:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f97_b4906:
    jmp L_f97_b4914
L_f97_b4908:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f97_b4911
L_f97_b4910:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f97_b4913
L_f97_b4911:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r14, %rcx
    movb %cl, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f97_b4913:
L_f97_b4914:
    jmp L_f97_b4896
L_f97_b4844:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f97_b4845:
    leaq -88(%rbp), %r8
    leaq L_str_4(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $2, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -176(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -176(%rbp), %rax
    movq %rax, -456(%rbp)
    leaq -176(%rbp), %r8
    movq 8(%r8), %r12
    movq %rbx, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f97_b4849
    jmp L_f97_b4848
L_f97_b4851:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -456(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r12, %r8
    movq %r8, 8(%rbx)
    jmp L_f97_b4853
L_f97_b4858:
    leaq -104(%rbp), %r8
    leaq L_str_5(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $2, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -232(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -232(%rbp), %rax
    movq %rax, -472(%rbp)
    leaq -232(%rbp), %r8
    movq 8(%r8), %r12
    movq %rbx, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f97_b4862
    jmp L_f97_b4861
L_f97_b4864:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -472(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r12, %r8
    movq %r8, 8(%rbx)
    jmp L_f97_b4866
L_f97_b4871:
    leaq -120(%rbp), %r8
    leaq L_str_6(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $2, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -288(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -288(%rbp), %rax
    movq %rax, -480(%rbp)
    leaq -288(%rbp), %r8
    movq 8(%r8), %r12
    movq %rbx, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f97_b4875
    jmp L_f97_b4874
L_f97_b4877:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -480(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r12, %r8
    movq %r8, 8(%rbx)
    jmp L_f97_b4879
L_f97_b4884:
    leaq -136(%rbp), %r8
    leaq L_str_7(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $2, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -344(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -344(%rbp), %rax
    movq %rax, -488(%rbp)
    leaq -344(%rbp), %r8
    movq 8(%r8), %r12
    movq %rbx, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f97_b4888
    jmp L_f97_b4887
L_f97_b4890:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -488(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r12, %r8
    movq %r8, 8(%rbx)
    jmp L_f97_b4892
L_f97_b4903:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -496(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r12, %r8
    movq %r8, 8(%rbx)
    jmp L_f97_b4905

.globl won_has_leading_dash
.p2align 4
won_has_leading_dash:
    subq $8, %rsp
    movq %rdi, %r8
L_f98_b430:
    movq 8(%r8), %r9
    testq %r9, %r9
    jne L_f98_b432
L_f98_b431:
    xorl %eax, %eax
    addq $8, %rsp
    ret
L_f98_b432:
    movq (%r8), %r9
    movzbq (%r9), %r8
    cmpq $45, %r8
    sete %al
    movzbq %al, %r10
    movq %r10, %rax
    addq $8, %rsp
    ret

.globl won_is_valid_version_spec
.p2align 4
won_is_valid_version_spec:
    subq $8, %rsp
    movq %rdi, %r8
L_f99_b434:
    movq 8(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movl $1, %r9d
    testq %r11, %r11
    je L_f99_b435
    movq %r9, %r10
    jmp L_f99_b436
L_f99_b435:
    movq 8(%r8), %r9
    cmpq $64, %r9
    seta %al
    movzbq %al, %rdi
    movq %rdi, %r10
L_f99_b436:
    testq %r10, %r10
    jne L_f99_b437
L_f99_b438:
    xorl %r9d, %r9d
    movq %r9, %r10
.p2align 5
L_f99_b440:
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jae L_f99_b442
L_f99_b441:
    movq (%r8), %r9
    movzbq (%r9,%r10,1), %r11
    cmpq $48, %r11
    setae %al
    movzbq %al, %rdi
    xorl %r9d, %r9d
    testq %rdi, %rdi
    je L_f99_b441_else
    jmp L_f99_b443
L_f99_b441_else:
    movq %r9, %rsi
    jmp L_f99_b444
L_f99_b443:
    cmpq $57, %r11
    setbe %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f99_b444:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f99_b445
    movq %r9, %rdi
    jmp L_f99_b446
L_f99_b445:
    cmpq $65, %r11
    setae %al
    movzbq %al, %rsi
    xorl %r9d, %r9d
    testq %rsi, %rsi
    je L_f99_b445_else
    jmp L_f99_b447
L_f99_b445_else:
    movq %r9, %rdi
    jmp L_f99_b448
.p2align 5
L_f99_b446:
    movl $1, %esi
    testq %rdi, %rdi
    je L_f99_b449
    movq %rsi, %r9
    jmp L_f99_b450
L_f99_b447:
    cmpq $90, %r11
    setbe %al
    movzbq %al, %rdx
    movq %rdx, %rdi
L_f99_b448:
    jmp L_f99_b446
L_f99_b449:
    cmpq $97, %r11
    setae %al
    movzbq %al, %rsi
    xorl %edi, %edi
    testq %rsi, %rsi
    je L_f99_b449_else
    jmp L_f99_b451
L_f99_b449_else:
    movq %rdi, %r9
    jmp L_f99_b452
.p2align 5
L_f99_b450:
    movl $1, %esi
    testq %r9, %r9
    je L_f99_b453
    movq %rsi, %rdi
    jmp L_f99_b454
L_f99_b451:
    cmpq $122, %r11
    setbe %al
    movzbq %al, %rdx
    movq %rdx, %r9
L_f99_b452:
    jmp L_f99_b450
L_f99_b453:
    cmpq $46, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f99_b454:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f99_b455
    movq %r9, %rsi
    jmp L_f99_b456
L_f99_b455:
    cmpq $45, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f99_b456:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f99_b457
    movq %r9, %rdi
    jmp L_f99_b458
L_f99_b457:
    cmpq $95, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f99_b458:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f99_b459
    movq %r9, %rsi
    jmp L_f99_b460
L_f99_b459:
    cmpq $42, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f99_b460:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f99_b461
    movq %r9, %rdi
    jmp L_f99_b462
L_f99_b461:
    cmpq $94, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f99_b462:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f99_b463
    movq %r9, %rsi
    jmp L_f99_b464
L_f99_b463:
    cmpq $126, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f99_b464:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f99_b465
    movq %r9, %rdi
    jmp L_f99_b466
L_f99_b465:
    cmpq $60, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f99_b466:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f99_b467
    movq %r9, %rsi
    jmp L_f99_b468
L_f99_b467:
    cmpq $61, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f99_b468:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f99_b469
    movq %r9, %rdi
    jmp L_f99_b470
L_f99_b469:
    cmpq $62, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f99_b470:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f99_b471
    movq %r9, %rsi
    jmp L_f99_b472
L_f99_b471:
    cmpq $44, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f99_b472:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f99_b473
    movq %r9, %rdi
    jmp L_f99_b474
L_f99_b473:
    cmpq $32, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f99_b474:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f99_b475
    movq %r9, %rsi
    jmp L_f99_b476
L_f99_b475:
    cmpq $43, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f99_b476:
    testq %rsi, %rsi
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    jne L_f99_b477
L_f99_b478:
    addq $1, %r10
    jmp L_f99_b440
L_f99_b437:
    xorl %eax, %eax
    addq $8, %rsp
    ret
L_f99_b442:
    movl $1, %eax
    addq $8, %rsp
    ret
L_f99_b477:
    xorl %eax, %eax
    addq $8, %rsp
    ret

.globl won_is_valid_header_name
.p2align 4
won_is_valid_header_name:
    pushq %rbx
    movq %rdi, %r8
L_f100_b480:
    movq 8(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movl $1, %r9d
    testq %r11, %r11
    je L_f100_b481
    movq %r9, %r10
    jmp L_f100_b482
L_f100_b481:
    movq 8(%r8), %r9
    cmpq $128, %r9
    seta %al
    movzbq %al, %rdi
    movq %rdi, %r10
L_f100_b482:
    testq %r10, %r10
    jne L_f100_b483
L_f100_b484:
    xorl %r9d, %r9d
    xorl %r10d, %r10d
    movq %r9, %r11
    movq %r10, %rdi
.p2align 5
L_f100_b486:
    movq 8(%r8), %r9
    cmpq %r9, %rdi
    jae L_f100_b488
L_f100_b487:
    movq (%r8), %r9
    movzbq (%r9,%rdi,1), %r10
    testq %rdi, %rdi
    sete %al
    movzbq %al, %rsi
    xorl %r9d, %r9d
    testq %rsi, %rsi
    je L_f100_b487_else
    jmp L_f100_b489
L_f100_b487_else:
    movq %r9, %rdx
    jmp L_f100_b490
L_f100_b489:
    movzbq %r10b, %r9
    cmpq $47, %r9
    sete %al
    movzbq %al, %rbx
    movl $1, %esi
    testq %rbx, %rbx
    je L_f100_b491
    movq %rsi, %rdx
    jmp L_f100_b492
.p2align 5
L_f100_b490:
    testq %rdx, %rdx
    je L_f100_b494
    jmp L_f100_b493
L_f100_b491:
    cmpq $45, %r9
    sete %al
    movzbq %al, %rbx
    movq %rbx, %rdx
L_f100_b492:
    jmp L_f100_b490
L_f100_b494:
    movzbq %r10b, %r10
    cmpq $48, %r10
    setae %al
    movzbq %al, %rsi
    xorl %r9d, %r9d
    testq %rsi, %rsi
    je L_f100_b494_else
    jmp L_f100_b496
L_f100_b494_else:
    movq %r9, %rdx
    jmp L_f100_b497
L_f100_b496:
    cmpq $57, %r10
    setbe %al
    movzbq %al, %rsi
    movq %rsi, %rdx
L_f100_b497:
    movl $1, %r9d
    testq %rdx, %rdx
    je L_f100_b498
    movq %r9, %rsi
    jmp L_f100_b499
L_f100_b498:
    cmpq $65, %r10
    setae %al
    movzbq %al, %rdx
    xorl %r9d, %r9d
    testq %rdx, %rdx
    je L_f100_b498_else
    jmp L_f100_b500
L_f100_b498_else:
    movq %r9, %rsi
    jmp L_f100_b501
.p2align 5
L_f100_b499:
    movl $1, %edx
    testq %rsi, %rsi
    je L_f100_b502
    movq %rdx, %r9
    jmp L_f100_b503
L_f100_b500:
    cmpq $90, %r10
    setbe %al
    movzbq %al, %rbx
    movq %rbx, %rsi
L_f100_b501:
    jmp L_f100_b499
L_f100_b502:
    cmpq $97, %r10
    setae %al
    movzbq %al, %rdx
    xorl %esi, %esi
    testq %rdx, %rdx
    je L_f100_b502_else
    jmp L_f100_b504
L_f100_b502_else:
    movq %rsi, %r9
    jmp L_f100_b505
.p2align 5
L_f100_b503:
    movl $1, %edx
    testq %r9, %r9
    je L_f100_b506
    movq %rdx, %rsi
    jmp L_f100_b507
L_f100_b504:
    cmpq $122, %r10
    setbe %al
    movzbq %al, %rbx
    movq %rbx, %r9
L_f100_b505:
    jmp L_f100_b503
L_f100_b506:
    cmpq $46, %r10
    sete %al
    movzbq %al, %rdx
    movq %rdx, %rsi
L_f100_b507:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f100_b508
    movq %r9, %rdx
    jmp L_f100_b509
L_f100_b508:
    cmpq $45, %r10
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdx
L_f100_b509:
    movl $1, %r9d
    testq %rdx, %rdx
    je L_f100_b510
    movq %r9, %rsi
    jmp L_f100_b511
L_f100_b510:
    cmpq $95, %r10
    sete %al
    movzbq %al, %rdx
    movq %rdx, %rsi
L_f100_b511:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f100_b512
    movq %r9, %rdx
    jmp L_f100_b513
L_f100_b512:
    cmpq $47, %r10
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdx
L_f100_b513:
    movl $1, %r9d
    testq %rdx, %rdx
    je L_f100_b514
    movq %r9, %rsi
    jmp L_f100_b515
L_f100_b514:
    cmpq $43, %r10
    sete %al
    movzbq %al, %rdx
    movq %rdx, %rsi
L_f100_b515:
    testq %rsi, %rsi
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    jne L_f100_b516
L_f100_b517:
    cmpq $46, %r10
    sete %al
    movzbq %al, %rsi
    xorl %r9d, %r9d
    testq %rsi, %rsi
    je L_f100_b517_else
    jmp L_f100_b519
L_f100_b517_else:
    movq %r9, %rdx
    jmp L_f100_b520
L_f100_b519:
    movq %r11, %rdx
L_f100_b520:
    testq %rdx, %rdx
    jne L_f100_b521
L_f100_b522:
    cmpq $46, %r10
    sete %al
    movzbq %al, %r11
    addq $1, %rdi
    jmp L_f100_b486
L_f100_b483:
    xorl %eax, %eax
    popq %rbx
    ret
L_f100_b488:
    movl $1, %eax
    popq %rbx
    ret
L_f100_b493:
    xorl %eax, %eax
    popq %rbx
    ret
L_f100_b516:
    xorl %eax, %eax
    popq %rbx
    ret
L_f100_b521:
    xorl %eax, %eax
    popq %rbx
    ret

.globl won_resolve_wonc
.p2align 4
won_resolve_wonc:
    pushq %rbp
    movq %rsp, %rbp
    subq $912, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
L_f101_b5268:
    leaq -64(%rbp), %r12
    leaq -80(%rbp), %r8
    leaq L_str_9(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $8, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    leaq -608(%rbp), %r8
    movq $0, (%r8)
    leaq -608(%rbp), %r13
    movq %r10, %rdi
    movl $8, %esi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_getenv
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r9
    leaq -648(%rbp), %r10
    movq %r8, (%r10)
    movq -608(%rbp), %r11
    movq %r11, 8(%r10)
    movq %r9, %rcx
    movb %cl, 16(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %r8
    movzbq 16(%r8), %r9
    xorl %r8d, %r8d
    testq %r9, %r9
    je L_f101_b5268_else
    jmp L_f101_b5271
L_f101_b5268_else:
    movq %r8, %r10
    jmp L_f101_b5272
L_f101_b5271:
    leaq -104(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r11
    movq %r11, %r10
L_f101_b5272:
    testq %r10, %r10
    je L_f101_b5296
    jmp L_f101_b5273
L_f101_b5276:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f101_b5282
L_f101_b5277:
    testq %r14, %r14
    ja L_f101_b5279
L_f101_b5280:
L_f101_b5281:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f101_b5282:
    leaq -712(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -152(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %r12
    movzbq 16(%r12), %r8
    testq %r8, %r8
    jne L_f101_b5292
L_f101_b5293:
    jmp L_f101_b5294
L_f101_b5296:
    leaq -104(%rbp), %r12
    movzbq 16(%r12), %r8
    testq %r8, %r8
    jne L_f101_b5299
L_f101_b5300:
L_f101_b5301:
    leaq -184(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -208(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -224(%rbp), %r8
    movq $0, (%r8)
    leaq -224(%rbp), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_exe_path
    movq %rax, %r12
    movq -224(%rbp), %r9
    testq %r9, %r9
    jbe L_f101_b5328
L_f101_b5310:
    leaq -256(%rbp), %r13
    movq -224(%rbp), %r14
    leaq -832(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -856(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -856(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f101_b5314
L_f101_b5313:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f101_b5319
L_f101_b5314:
    testq %r14, %r14
    ja L_f101_b5316
L_f101_b5317:
L_f101_b5318:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f101_b5319:
    leaq -856(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -208(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r13d
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq %r13, %r12
    jmp L_f101_b5329
L_f101_b5328:
    leaq -280(%rbp), %r13
    movq %r13, %rdi
    xorl %esi, %esi
    call won_arg_str
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -208(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, %r12
L_f101_b5329:
    movq $-1, %r8
    xorl %r9d, %r9d
    movq %r8, %r10
    movq %r9, %r11
.p2align 5
L_f101_b5334:
    leaq -208(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r11
    jae L_f101_b5336
L_f101_b5335:
    movq -208(%rbp), %r9
    movzbq (%r9,%r11,1), %r8
    cmpq $47, %r8
    jne L_f101_b5338
    jmp L_f101_b5337
L_f101_b5336:
    testq %r10, %r10
    jl L_f101_b5341
    jmp L_f101_b5340
L_f101_b5337:
    movq %r11, %r8
    movq %r8, %r10
    jmp L_f101_b5339
L_f101_b5338:
L_f101_b5339:
    addq $1, %r11
    jmp L_f101_b5334
L_f101_b5341:
.p2align 5
L_f101_b5342:
    leaq -416(%rbp), %r13
    leaq -432(%rbp), %r9
    leaq L_str_11(%rip), %r10
    movq %r10, %rcx
    movq %rcx, (%r9)
    leaq 8(%r9), %r11
    movl $8, %r10d
    movq %r10, %rcx
    movq %rcx, (%r11)
    movq (%r9), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $8, %edx
    call won___won_mod_std_env_env__env_get
    leaq -456(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -456(%rbp), %r9
    movzbq 16(%r9), %r10
    xorl %r9d, %r9d
    testq %r10, %r10
    je L_f101_b5342_else
    jmp L_f101_b5352
L_f101_b5342_else:
    movq %r9, %r8
    jmp L_f101_b5353
L_f101_b5343:
    leaq -352(%rbp), %r9
    movq %rbx, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r12, %r12
    je L_f101_b5349
    jmp L_f101_b5348
L_f101_b5352:
    leaq -456(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    seta %al
    movzbq %al, %r11
    movq %r11, %r8
L_f101_b5353:
    testq %r8, %r8
    je L_f101_b5355
L_f101_b5354:
    leaq -480(%rbp), %r13
    movq -456(%rbp), %r10
    leaq -456(%rbp), %r8
    movq 8(%r8), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -504(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -504(%rbp), %r10
    leaq -528(%rbp), %r11
    leaq L_str_12(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -456(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_env_env__env_free
    leaq -504(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -544(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    je L_f101_b5358
    jmp L_f101_b5357
L_f101_b5355:
    leaq -456(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_env_env__env_free
.p2align 5
L_f101_b5356:
    leaq -568(%rbp), %r13
    leaq -584(%rbp), %r10
    leaq L_str_13(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    movq %rbx, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r12, %r12
    je L_f101_b5367
    jmp L_f101_b5366
L_f101_b5357:
    leaq -504(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r12, %r12
    je L_f101_b5363
    jmp L_f101_b5362
L_f101_b5273:
    leaq -128(%rbp), %r12
    movq -104(%rbp), %r13
    leaq -104(%rbp), %r8
    movq 8(%r8), %r14
    leaq -688(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -712(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -712(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f101_b5277
    jmp L_f101_b5276
L_f101_b5279:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f101_b5281
L_f101_b5292:
    movq (%r12), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%r12)
    leaq 8(%r12), %r9
    movq $0, (%r9)
    movb $0, 16(%r12)
L_f101_b5294:
    leaq -152(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f101_b5299:
    movq (%r12), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%r12)
    leaq 8(%r12), %r9
    movq $0, (%r9)
    movb $0, 16(%r12)
    jmp L_f101_b5301
L_f101_b5316:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f101_b5318
L_f101_b5340:
    leaq -328(%rbp), %r13
    movq -208(%rbp), %r11
    leaq 1(%r10), %r9
    movq %r9, %r10
    movq %r13, %rdi
    movq %r11, %rsi
    movq %r10, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -352(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -352(%rbp), %r10
    leaq -376(%rbp), %r11
    leaq L_str_10(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -352(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -392(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    jne L_f101_b5343
L_f101_b5344:
    leaq -352(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f101_b5342
L_f101_b5348:
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f101_b5349:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f101_b5358:
    leaq -504(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f101_b5356
L_f101_b5362:
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f101_b5363:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f101_b5366:
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f101_b5367:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_print_usage
.p2align 4
won_print_usage:
    pushq %rbp
    movq %rsp, %rbp
    subq $80, %rsp
L_f102_b573:
    leaq -16(%rbp), %r8
    leaq L_str_14(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $80, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -32(%rbp), %r8
    leaq L_str_15(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $30, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -48(%rbp), %r8
    leaq L_str_16(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $9, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -64(%rbp), %r8
    leaq L_str_17(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $74, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -80(%rbp), %r8
    leaq L_str_18(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $120, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    xorl %eax, %eax
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_has_flag
.p2align 4
won_has_flag:
    pushq %rbp
    movq %rsp, %rbp
    subq $352, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %r8
    movq %rsi, %r9
L_f103_b5513:
    leaq -64(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movl $2, %r9d
    movq %r8, %rax
    movslq %eax, %rax
    movq %rax, -336(%rbp)
    movq %r9, %r12
.p2align 5
L_f103_b5514:
    movslq %r12d, %r13
    cmpq -336(%rbp), %r13
    jge L_f103_b5555
L_f103_b5515:
    leaq -96(%rbp), %r14
    leaq -160(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -184(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r13, %r13
    setl %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f103_b5517
    movq %r8, %r10
L_f103_b5518:
    testq %r10, %r10
    je L_f103_b5520
L_f103_b5519:
    leaq -184(%rbp), %r8
    movq %r14, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f103_b5544
L_f103_b5523:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f103_b5529
L_f103_b5524:
    testq %rbx, %rbx
    ja L_f103_b5526
L_f103_b5527:
L_f103_b5528:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f103_b5529:
    leaq -184(%rbp), %r8
    movq %r14, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f103_b5544:
    leaq -120(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -120(%rbp), %r8
    leaq -64(%rbp), %r9
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq (%r8), %r10
    movq 8(%r8), %r11
    movq -280(%rbp), %rbx
    leaq -280(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r11
    je L_f103_b5548
L_f103_b5547:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f103_b5553
L_f103_b5548:
    testq %r11, %r11
    jne L_f103_b5551
L_f103_b5550:
    movl $1, %r8d
    movq %r8, %r9
L_f103_b5553:
    testq %r9, %r9
    je L_f103_b5557
L_f103_b5556:
    leaq -120(%rbp), %r14
    movq 16(%r14), %r8
    testq %r8, %r8
    jbe L_f103_b5562
    jmp L_f103_b5561
L_f103_b5557:
    addq $1, %r13
    movslq %r13d, %r15
    leaq -120(%rbp), %r13
    movq 16(%r13), %r8
    testq %r8, %r8
    jbe L_f103_b5569
    jmp L_f103_b5568
L_f103_b5562:
    jmp L_f103_b5563
L_f103_b5569:
L_f103_b5570:
    movq %r15, %r12
    jmp L_f103_b5514
L_f103_b5517:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movslq %r8d, %r8
    cmpq %r8, %r13
    setge %al
    movzbq %al, %r9
    movq %r9, %r10
    jmp L_f103_b5518
L_f103_b5520:
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -344(%rbp)
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %rbx
    leaq -184(%rbp), %r15
    movq %r15, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f103_b5524
    jmp L_f103_b5523
L_f103_b5526:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -344(%rbp), %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %rbx, %r8
    movq %r8, 8(%r15)
    jmp L_f103_b5528
L_f103_b5551:
    movq %r10, %rdi
    movq %rbx, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %r9
    jmp L_f103_b5553
L_f103_b5555:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f103_b5561:
    movq (%r14), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%r14)
    leaq 8(%r14), %r9
    movq $0, (%r9)
    leaq 16(%r14), %r14
    movq $0, (%r14)
L_f103_b5563:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f103_b5568:
    movq (%r13), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%r13)
    leaq 8(%r13), %r9
    movq $0, (%r9)
    leaq 16(%r13), %r13
    movq $0, (%r13)
    jmp L_f103_b5570

.globl won_cmd_version
.p2align 4
won_cmd_version:
    pushq %rbp
    movq %rsp, %rbp
    subq $64, %rsp
    movq %rdi, %r10
L_f104_b585:
    leaq -24(%rbp), %r11
    leaq L_str_19(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f104_b587
L_f104_b586:
    leaq -40(%rbp), %r8
    leaq L_str_20(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $199, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f104_b588
L_f104_b587:
    leaq -56(%rbp), %r8
    leaq L_str_21(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $64, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
L_f104_b588:
    xorl %eax, %eax
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_doctor
.p2align 4
won_cmd_doctor:
    pushq %rbp
    movq %rsp, %rbp
    subq $1408, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1384(%rbp)
L_f105_b5718:
    leaq -72(%rbp), %r12
    movq %r12, %rdi
    call won_resolve_wonc
    leaq -96(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -152(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -152(%rbp), %r12
    leaq -176(%rbp), %r8
    leaq L_str_22(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -1032(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 8(%r12), %r8
    testq %r8, %r8
    jbe L_f105_b5726
    jmp L_f105_b5720
L_f105_b5722:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f105_b5725
L_f105_b5723:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%r12), %r8
    addq $1, %r8
    movq %r8, 8(%r12)
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f105_b5725:
    jmp L_f105_b5727
L_f105_b5726:
L_f105_b5727:
    leaq -1032(%rbp), %r8
    leaq -1072(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -1072(%rbp), %r13
    leaq -1072(%rbp), %r8
    movq 8(%r8), %r14
    movq %r12, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f105_b5731
L_f105_b5730:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f105_b5736
L_f105_b5731:
    testq %r14, %r14
    ja L_f105_b5733
L_f105_b5734:
L_f105_b5735:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f105_b5736:
    leaq -208(%rbp), %r12
    leaq -96(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -224(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -152(%rbp), %r8
    leaq -1120(%rbp), %r9
    movq %r9, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -1136(%rbp), %r9
    movq $0, (%r9)
    leaq -1144(%rbp), %r9
    movq $1, (%r9)
    movq -1120(%rbp), %r10
    leaq -1120(%rbp), %r9
    movq 8(%r9), %r11
    movq (%r8), %r13
    movq 8(%r8), %r14
    leaq -1136(%rbp), %r15
    leaq -1144(%rbp), %rax
    movq %rax, -1392(%rbp)
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    movq %r14, %rcx
    movq %r15, %r8
    movq -1392(%rbp), %r9
    xorl %eax, %eax
    call won_rt_exec
    movq %rax, %rbx
    leaq -1184(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    movq -1144(%rbp), %r10
    movq %r10, 24(%r8)
    leaq -1240(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    testq %rbx, %rbx
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f105_b5749
    jmp L_f105_b5740
L_f105_b5742:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f105_b5748
L_f105_b5743:
    testq %r14, %r14
    ja L_f105_b5745
L_f105_b5746:
L_f105_b5747:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f105_b5748:
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    jmp L_f105_b5750
L_f105_b5749:
L_f105_b5750:
    leaq -1240(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -256(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -280(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -304(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -304(%rbp), %rbx
    leaq -328(%rbp), %r8
    leaq L_str_23(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $9, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -1304(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 8(%rbx), %r8
    testq %r8, %r8
    jbe L_f105_b5759
    jmp L_f105_b5753
L_f105_b5755:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f105_b5758
L_f105_b5756:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f105_b5758:
    jmp L_f105_b5760
L_f105_b5759:
L_f105_b5760:
    leaq -1304(%rbp), %r8
    leaq -1344(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -1344(%rbp), %r12
    leaq -1344(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f105_b5764
L_f105_b5763:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f105_b5769
L_f105_b5764:
    testq %r13, %r13
    ja L_f105_b5766
L_f105_b5767:
L_f105_b5768:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f105_b5769:
    leaq -360(%rbp), %rbx
    leaq -376(%rbp), %r10
    leaq L_str_24(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -304(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -408(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -424(%rbp), %r10
    leaq L_str_25(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $20, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %rbx
    testq %rbx, %rbx
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    jne L_f105_b5772
L_f105_b5773:
    movq %rbx, %r13
.p2align 5
L_f105_b5774:
    testq %r13, %r13
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f105_b5783
    jmp L_f105_b5782
L_f105_b5775:
    leaq -496(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    movq %r10, %r12
L_f105_b5776:
    testq %r12, %r12
    jne L_f105_b5777
L_f105_b5778:
    movq %rbx, %r13
L_f105_b5779:
    leaq -496(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_env_env__env_free
    jmp L_f105_b5774
L_f105_b5783:
    movq %r13, %r12
.p2align 5
L_f105_b5784:
    leaq -256(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f105_b5784_else
    jmp L_f105_b5792
L_f105_b5784_else:
    movq %r8, %r15
    jmp L_f105_b5793
L_f105_b5785:
    leaq -632(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    movq %r10, %rbx
L_f105_b5786:
    testq %rbx, %rbx
    jne L_f105_b5787
L_f105_b5788:
    movq %r13, %r12
.p2align 5
L_f105_b5789:
    leaq -632(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_env_env__env_free
    jmp L_f105_b5784
L_f105_b5790:
    leaq -680(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f105_b5791:
    movq -1400(%rbp), %r12
    jmp L_f105_b5789
L_f105_b5792:
    leaq -408(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    movq %r10, %r15
    jmp L_f105_b5793
L_f105_b5794:
    leaq -752(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -776(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -776(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -776(%rbp), %r10
    leaq -800(%rbp), %r11
    leaq L_str_31(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $59, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    testq %r15, %r15
    je L_f105_b5798
    jmp L_f105_b5797
L_f105_b5795:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_39(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $17, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -96(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_40(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $5, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -256(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    andq $1, %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    leaq L_str_41(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $9, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -408(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    andq $1, %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    leaq L_str_42(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $12, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %r10
    andq $1, %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f105_b5796:
    testq %r15, %r15
    je L_f105_b5803
    jmp L_f105_b5802
L_f105_b5797:
    leaq -776(%rbp), %r10
    leaq -816(%rbp), %r11
    leaq L_str_32(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f105_b5799
L_f105_b5798:
    leaq -776(%rbp), %r10
    leaq -832(%rbp), %r11
    leaq L_str_33(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
L_f105_b5799:
    leaq -776(%rbp), %r10
    leaq -848(%rbp), %r11
    leaq L_str_34(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $15, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -776(%rbp), %r10
    leaq -96(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -776(%rbp), %r10
    leaq -864(%rbp), %r11
    leaq L_str_35(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -776(%rbp), %r10
    leaq -256(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -776(%rbp), %r10
    leaq -880(%rbp), %r11
    leaq L_str_36(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -776(%rbp), %r10
    leaq -408(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -776(%rbp), %r10
    leaq -896(%rbp), %r11
    leaq L_str_37(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $24, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -776(%rbp), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -776(%rbp), %r10
    leaq -912(%rbp), %r11
    leaq L_str_38(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $48, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -776(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -776(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
L_f105_b5800:
    leaq -776(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f105_b5801:
    jmp L_f105_b5796
L_f105_b5802:
    jmp L_f105_b5805
L_f105_b5803:
L_f105_b5804:
    jmp L_f105_b5811
L_f105_b5805:
    leaq -304(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f105_b5806:
L_f105_b5807:
    leaq -152(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f105_b5808:
L_f105_b5809:
    leaq -96(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f105_b5810
L_f105_b5811:
    leaq -304(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f105_b5812:
L_f105_b5813:
    leaq -152(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f105_b5814:
L_f105_b5815:
    leaq -96(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f105_b5816
L_f105_b5720:
    movq %r12, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f105_b5723
    jmp L_f105_b5722
L_f105_b5733:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r14, %r8
    movq %r8, 8(%r12)
    jmp L_f105_b5735
L_f105_b5740:
    leaq -1240(%rbp), %r13
    movq -1136(%rbp), %r14
    movq %r13, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f105_b5743
    jmp L_f105_b5742
L_f105_b5745:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %rbx, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r14, %r8
    movq %r8, 8(%r13)
    jmp L_f105_b5747
L_f105_b5753:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f105_b5756
    jmp L_f105_b5755
L_f105_b5766:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f105_b5768
L_f105_b5772:
    leaq -456(%rbp), %r12
    leaq -472(%rbp), %r8
    leaq L_str_26(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $8, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $8, %edx
    call won___won_mod_std_env_env__env_get
    leaq -496(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -496(%rbp), %r8
    movzbq 16(%r8), %r9
    xorl %r8d, %r8d
    testq %r9, %r9
    je L_f105_b5772_else
    jmp L_f105_b5775
L_f105_b5772_else:
    movq %r8, %r12
    jmp L_f105_b5776
L_f105_b5777:
    leaq -520(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -544(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -544(%rbp), %r10
    movq -496(%rbp), %r11
    leaq -496(%rbp), %r8
    movq 8(%r8), %r14
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    leaq -544(%rbp), %r10
    leaq -568(%rbp), %r11
    leaq L_str_27(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    movq -544(%rbp), %r10
    leaq -544(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_file_exists
    movq %rax, %r14
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_strings_string__string_free
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    movq %r14, %r13
    jmp L_f105_b5779
L_f105_b5782:
    leaq -592(%rbp), %rbx
    leaq -608(%rbp), %r8
    leaq L_str_28(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $4, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $4, %edx
    call won___won_mod_std_env_env__env_get
    leaq -632(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -632(%rbp), %r8
    movzbq 16(%r8), %r9
    xorl %r8d, %r8d
    testq %r9, %r9
    je L_f105_b5782_else
    jmp L_f105_b5785
L_f105_b5782_else:
    movq %r8, %rbx
    jmp L_f105_b5786
L_f105_b5787:
    leaq -656(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -680(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -680(%rbp), %r10
    movq -632(%rbp), %r11
    leaq -632(%rbp), %r8
    movq 8(%r8), %r14
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    leaq -680(%rbp), %r10
    leaq -704(%rbp), %r11
    leaq L_str_29(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $26, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    movq -680(%rbp), %r10
    leaq -680(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_file_exists
    movq %rax, -1400(%rbp)
    leaq -680(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_strings_string__string_free
    jmp L_f105_b5790
L_f105_b5793:
    leaq -728(%rbp), %r10
    leaq L_str_30(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1384(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f105_b5795
    jmp L_f105_b5794
L_f105_b5810:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f105_b5816:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_default_agents_md
.p2align 4
won_default_agents_md:
    pushq %rbp
    movq %rsp, %rbp
    subq $656, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -648(%rbp)
L_f106_b6099:
    leaq -64(%rbp), %r12
    leaq -80(%rbp), %r8
    leaq L_str_43(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $37, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -208(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -232(%rbp), %r13
    movq -208(%rbp), %r14
    leaq -208(%rbp), %r8
    movq 8(%r8), %r15
    leaq -272(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -296(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -296(%rbp), %rbx
    movq %rbx, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f106_b6104
L_f106_b6103:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f106_b6109
L_f106_b6104:
    testq %r15, %r15
    jbe L_f106_b6107
L_f106_b6106:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r15, %r8
    movq %r8, 8(%rbx)
    jmp L_f106_b6108
L_f106_b6107:
L_f106_b6108:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f106_b6109:
    leaq -296(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r12, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %rbx
    leaq -128(%rbp), %r8
    leaq L_str_44(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $76, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -376(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -376(%rbp), %r12
    leaq -376(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f106_b6122
L_f106_b6121:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f106_b6127
L_f106_b6122:
    testq %r13, %r13
    jbe L_f106_b6125
L_f106_b6124:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f106_b6126
L_f106_b6125:
L_f106_b6126:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f106_b6127:
    leaq -104(%rbp), %rbx
    leaq -144(%rbp), %r8
    leaq L_str_45(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $142, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -432(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -432(%rbp), %r12
    leaq -432(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f106_b6132
L_f106_b6131:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f106_b6137
L_f106_b6132:
    testq %r13, %r13
    jbe L_f106_b6135
L_f106_b6134:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f106_b6136
L_f106_b6135:
L_f106_b6136:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f106_b6137:
    leaq -104(%rbp), %rbx
    leaq -160(%rbp), %r8
    leaq L_str_46(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $73, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -488(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -488(%rbp), %r12
    leaq -488(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f106_b6142
L_f106_b6141:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f106_b6147
L_f106_b6142:
    testq %r13, %r13
    jbe L_f106_b6145
L_f106_b6144:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f106_b6146
L_f106_b6145:
L_f106_b6146:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f106_b6147:
    leaq -104(%rbp), %rbx
    leaq -176(%rbp), %r8
    leaq L_str_47(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $90, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -544(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -544(%rbp), %r12
    leaq -544(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f106_b6152
L_f106_b6151:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f106_b6157
L_f106_b6152:
    testq %r13, %r13
    jbe L_f106_b6155
L_f106_b6154:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f106_b6156
L_f106_b6155:
L_f106_b6156:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f106_b6157:
    leaq -104(%rbp), %rbx
    leaq -192(%rbp), %r8
    leaq L_str_48(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $80, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -600(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -600(%rbp), %r12
    leaq -600(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f106_b6162
L_f106_b6161:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f106_b6167
L_f106_b6162:
    testq %r13, %r13
    jbe L_f106_b6165
L_f106_b6164:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f106_b6166
L_f106_b6165:
L_f106_b6166:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f106_b6167:
    leaq -104(%rbp), %r8
    movq -648(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_new
.p2align 4
won_cmd_new:
    pushq %rbp
    movq %rsp, %rbp
    subq $1648, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1632(%rbp)
L_f107_b6265:
    movq -1632(%rbp), %rax
    movslq %eax, %rax
    movq %rax, -1640(%rbp)
    movq -1640(%rbp), %rax
    cmpq $3, %rax
    jl L_f107_b6266
L_f107_b6267:
    leaq -88(%rbp), %r13
    leaq -1472(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1496(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movl $2, %r9d
    movslq %r8d, %r8
    cmpq %r8, %r9
    jl L_f107_b6273
L_f107_b6272:
    leaq -1496(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f107_b6297
L_f107_b6276:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f107_b6282
L_f107_b6277:
    testq %r15, %r15
    ja L_f107_b6279
L_f107_b6280:
L_f107_b6281:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f107_b6282:
    leaq -1496(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f107_b6297:
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movl $1, %r9d
    testq %r11, %r11
    je L_f107_b6299
    movq %r9, %r10
    jmp L_f107_b6300
L_f107_b6299:
    movq 8(%r8), %r9
    cmpq $64, %r9
    seta %al
    movzbq %al, %rdi
    movq %rdi, %r10
L_f107_b6300:
    testq %r10, %r10
    je L_f107_b6302
L_f107_b6301:
    xorl %r9d, %r9d
    movq %r9, %r10
    jmp L_f107_b6328
L_f107_b6302:
    xorl %r9d, %r9d
    movq %r9, %r11
.p2align 5
L_f107_b6304:
    movq 8(%r8), %r13
    cmpq %r13, %r11
    jae L_f107_b6306
L_f107_b6305:
    movq (%r8), %r13
    movzbq (%r13,%r11,1), %r14
    cmpq $97, %r14
    setae %al
    movzbq %al, %r15
    xorl %r13d, %r13d
    testq %r15, %r15
    je L_f107_b6305_else
    jmp L_f107_b6307
L_f107_b6305_else:
    movq %r13, %rbx
    jmp L_f107_b6308
L_f107_b6306:
    movl $1, %r13d
    movq %r13, %r10
    jmp L_f107_b6328
L_f107_b6307:
    cmpq $122, %r14
    setbe %al
    movzbq %al, %r15
    movq %r15, %rbx
L_f107_b6308:
    cmpq $48, %r14
    setae %al
    movzbq %al, %r15
    xorl %r13d, %r13d
    testq %r15, %r15
    je L_f107_b6308_else
    jmp L_f107_b6309
L_f107_b6308_else:
    movq %r13, %r9
    jmp L_f107_b6310
L_f107_b6309:
    cmpq $57, %r14
    setbe %al
    movzbq %al, %r15
    movq %r15, %r9
L_f107_b6310:
    cmpq $95, %r14
    sete %al
    movzbq %al, %r15
    movl $1, %r13d
    testq %r15, %r15
    je L_f107_b6311
    movq %r13, %rdi
    jmp L_f107_b6312
L_f107_b6311:
    cmpq $45, %r14
    sete %al
    movzbq %al, %r15
    movq %r15, %rdi
L_f107_b6312:
    testq %r11, %r11
    jne L_f107_b6314
L_f107_b6313:
    movl $1, %r13d
    testq %rbx, %rbx
    je L_f107_b6316
    movq %r13, %rsi
    jmp L_f107_b6317
L_f107_b6314:
    movl $1, %r13d
    testq %rbx, %rbx
    je L_f107_b6321
    movq %r13, %rdx
    jmp L_f107_b6322
.p2align 5
L_f107_b6315:
    addq $1, %r11
    jmp L_f107_b6304
L_f107_b6316:
    movq %r9, %rsi
L_f107_b6317:
    testq %rsi, %rsi
    sete %al
    movzbq %al, %rbx
    testq %rbx, %rbx
    je L_f107_b6319
L_f107_b6318:
    xorl %ebx, %ebx
    movq %rbx, %r10
    jmp L_f107_b6328
L_f107_b6319:
    jmp L_f107_b6315
L_f107_b6321:
    movq %r9, %rdx
L_f107_b6322:
    movl $1, %ebx
    testq %rdx, %rdx
    je L_f107_b6323
    movq %rbx, %r13
    jmp L_f107_b6324
L_f107_b6323:
    movq %rdi, %r13
L_f107_b6324:
    testq %r13, %r13
    sete %al
    movzbq %al, %rbx
    testq %rbx, %rbx
    je L_f107_b6326
L_f107_b6325:
    xorl %ebx, %ebx
    movq %rbx, %r10
    jmp L_f107_b6328
L_f107_b6326:
    jmp L_f107_b6315
L_f107_b6328:
    testq %r10, %r10
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    jne L_f107_b6329
L_f107_b6330:
    leaq -176(%rbp), %rbx
    leaq -192(%rbp), %r10
    leaq L_str_52(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -216(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movl $3, %r9d
    movq %r8, %rbx
    movq %r9, %r13
.p2align 5
L_f107_b6334:
    movslq %r13d, %r14
    cmpq -1640(%rbp), %r14
    jge L_f107_b6336
L_f107_b6335:
    leaq -256(%rbp), %r12
    movq %r12, %rdi
    movq %r13, %rsi
    call won_arg_str
    leaq -280(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -280(%rbp), %r10
    leaq -304(%rbp), %r11
    leaq L_str_53(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f107_b6338
    jmp L_f107_b6337
L_f107_b6336:
    leaq -352(%rbp), %r12
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -368(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -392(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -392(%rbp), %r10
    leaq -416(%rbp), %r11
    leaq L_str_54(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -392(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -432(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__mkdir_all
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f107_b6345
    jmp L_f107_b6344
L_f107_b6338:
.p2align 5
L_f107_b6339:
    leaq 1(%r14), %r9
    movslq %r9d, %r13
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f107_b6334
L_f107_b6341:
    leaq -216(%rbp), %r8
    movq %r8, %rdi
    movq %r15, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %ebx
    jmp L_f107_b6339
L_f107_b6345:
L_f107_b6346:
    leaq -472(%rbp), %r13
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -488(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -512(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -512(%rbp), %r10
    leaq -536(%rbp), %r11
    leaq L_str_56(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -560(%rbp), %r13
    leaq -576(%rbp), %r10
    leaq L_str_57(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -600(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -600(%rbp), %r10
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -624(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -600(%rbp), %r10
    leaq -640(%rbp), %r11
    leaq L_str_58(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $68, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -512(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -656(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -600(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -672(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -704(%rbp), %r13
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -720(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -744(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -744(%rbp), %r10
    leaq -768(%rbp), %r11
    leaq L_str_59(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -792(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -816(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -216(%rbp), %r10
    leaq -840(%rbp), %r11
    leaq L_str_60(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f107_b6354
    jmp L_f107_b6353
L_f107_b6348:
    testq %rbx, %rbx
    jne L_f107_b6349
L_f107_b6350:
L_f107_b6351:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f107_b6352
L_f107_b6353:
    leaq -816(%rbp), %r10
    leaq -856(%rbp), %r11
    leaq L_str_61(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $147, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f107_b6355
L_f107_b6354:
    leaq -216(%rbp), %r10
    leaq -872(%rbp), %r11
    leaq L_str_62(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f107_b6357
    jmp L_f107_b6356
.p2align 5
L_f107_b6355:
    leaq -744(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -952(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -816(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -968(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -1000(%rbp), %r12
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1016(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1040(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1040(%rbp), %r10
    leaq -1064(%rbp), %r11
    leaq L_str_67(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1088(%rbp), %r12
    movq %r12, %rdi
    call won_default_agents_md
    leaq -1112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1040(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1136(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1112(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1152(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -1176(%rbp), %r10
    leaq L_str_68(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1632(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f107_b6363
    jmp L_f107_b6362
L_f107_b6356:
    leaq -816(%rbp), %r10
    leaq -888(%rbp), %r11
    leaq L_str_63(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $141, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f107_b6358
L_f107_b6357:
    leaq -216(%rbp), %r10
    leaq -904(%rbp), %r11
    leaq L_str_64(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f107_b6360
    jmp L_f107_b6359
.p2align 5
L_f107_b6358:
    jmp L_f107_b6355
L_f107_b6359:
    leaq -816(%rbp), %r10
    leaq -920(%rbp), %r11
    leaq L_str_65(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $111, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f107_b6361
L_f107_b6360:
    leaq -816(%rbp), %r10
    leaq -936(%rbp), %r11
    leaq L_str_66(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $67, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
L_f107_b6361:
    jmp L_f107_b6358
L_f107_b6362:
    leaq -1200(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1224(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1224(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1224(%rbp), %r10
    leaq -1248(%rbp), %r11
    leaq L_str_69(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $71, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1224(%rbp), %r10
    leaq -112(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1224(%rbp), %r10
    leaq -1264(%rbp), %r11
    leaq L_str_70(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1224(%rbp), %r10
    leaq -216(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1224(%rbp), %r10
    leaq -1280(%rbp), %r11
    leaq L_str_71(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1224(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1224(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f107_b6365
L_f107_b6363:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_72(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $21, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_73(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $12, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -216(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_74(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f107_b6364:
    jmp L_f107_b6367
L_f107_b6365:
    leaq -1224(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6366:
    jmp L_f107_b6364
L_f107_b6367:
    leaq -1112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6368:
L_f107_b6369:
    leaq -1040(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6370:
L_f107_b6371:
    leaq -816(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6372:
L_f107_b6373:
    leaq -744(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6374:
L_f107_b6375:
    leaq -600(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6376:
L_f107_b6377:
    leaq -512(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6378:
L_f107_b6379:
    leaq -392(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f107_b6380:
    testq %rbx, %rbx
    jne L_f107_b6381
L_f107_b6382:
L_f107_b6383:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f107_b6384
L_f107_b6266:
    leaq -64(%rbp), %r8
    leaq L_str_49(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $35, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f107_b6273:
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -1624(%rbp)
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r15
    leaq -1496(%rbp), %r14
    movq %r14, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f107_b6277
    jmp L_f107_b6276
L_f107_b6279:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1624(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r15, %r8
    movq %r8, 8(%r14)
    jmp L_f107_b6281
L_f107_b6329:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_50(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $37, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_51(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $45, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f107_b6337:
    leaq -328(%rbp), %r15
    movq -280(%rbp), %r10
    movq %r10, %rdi
    movl $11, %esi
    call won_unsafe_ptr_add
    movq %rax, %r12
    leaq -280(%rbp), %r8
    movq 8(%r8), %r9
    leaq -11(%r9), %r10
    movq %r15, %rdi
    movq %r12, %rsi
    movq %r10, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    testq %rbx, %rbx
    je L_f107_b6341
L_f107_b6340:
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f107_b6341
L_f107_b6344:
    leaq -448(%rbp), %r8
    leaq L_str_55(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $49, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -392(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f107_b6348
L_f107_b6349:
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f107_b6350
L_f107_b6352:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f107_b6381:
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f107_b6382
L_f107_b6384:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_unsafe_ptr_add
.p2align 4
won_unsafe_ptr_add:
    subq $8, %rsp
    movq %rdi, %r8
    movq %rsi, %r9
L_f108_b698:
    addq %r9, %r8
    movq %r8, %rax
    addq $8, %rsp
    ret

.globl won_pass_through_wonc
.p2align 4
won_pass_through_wonc:
    pushq %rbp
    movq %rsp, %rbp
    subq $800, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %r8
    movq %rsi, %rbx
    movq %rdx, %r12
L_f109_b6579:
    leaq -56(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -96(%rbp), %r13
    movq %r13, %rdi
    call won_resolve_wonc
    leaq -120(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -152(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -176(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -176(%rbp), %r13
    leaq -56(%rbp), %r8
    leaq -408(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 8(%r13), %r8
    testq %r8, %r8
    jbe L_f109_b6587
    jmp L_f109_b6581
L_f109_b6583:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f109_b6586
L_f109_b6584:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%r13), %r8
    addq $1, %r8
    movq %r8, 8(%r13)
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f109_b6586:
    jmp L_f109_b6588
L_f109_b6587:
L_f109_b6588:
    leaq -408(%rbp), %r8
    leaq -448(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -448(%rbp), %r14
    leaq -448(%rbp), %r8
    movq 8(%r8), %r15
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f109_b6592
L_f109_b6591:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f109_b6597
L_f109_b6592:
    testq %r15, %r15
    ja L_f109_b6594
L_f109_b6595:
L_f109_b6596:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f109_b6597:
    xorl %r8d, %r8d
    movq %rbx, %rax
    movslq %eax, %rax
    movq %rax, -744(%rbp)
    movq %r8, -760(%rbp)
    movq %r12, %r14
.p2align 5
L_f109_b6600:
    movslq %r14d, %r12
    cmpq -744(%rbp), %r12
    jge L_f109_b6644
L_f109_b6601:
    leaq -224(%rbp), %r15
    leaq -512(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -536(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r12, %r12
    setl %al
    movzbq %al, %r10
    movl $1, %r9d
    testq %r10, %r10
    je L_f109_b6603
    movq %r9, %r11
L_f109_b6604:
    testq %r11, %r11
    je L_f109_b6606
L_f109_b6605:
    leaq -536(%rbp), %r9
    movq %r15, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f109_b6630
L_f109_b6609:
    xorl %r9d, %r9d
    movq %r9, %r10
    jmp L_f109_b6615
L_f109_b6610:
    testq %rbx, %rbx
    ja L_f109_b6612
L_f109_b6613:
L_f109_b6614:
    movq (%r13), %r9
    movq 8(%r13), %r11
    movb $0, (%r9,%r11,1)
    movl $1, %r9d
    movq %r9, %r10
L_f109_b6615:
    leaq -536(%rbp), %r9
    movq %r15, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f109_b6630:
    leaq -248(%rbp), %r9
    movq %r9, %rdi
    movq %r15, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -248(%rbp), %r9
    leaq -272(%rbp), %r10
    leaq L_str_75(%rip), %r11
    movq %r11, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %rdi
    movl $1, %r11d
    movq %r11, %rcx
    movq %rcx, (%rdi)
    leaq -632(%rbp), %r11
    movq %r11, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -632(%rbp), %r10
    movq 8(%r10), %r11
    movq 8(%r9), %r10
    cmpq %r10, %r11
    jbe L_f109_b6633
L_f109_b6632:
    xorl %r10d, %r10d
    movq %r10, %rdi
    jmp L_f109_b6643
L_f109_b6633:
    movq (%r9), %r10
    movq -632(%rbp), %rbx
    cmpq %r11, %r11
    je L_f109_b6637
L_f109_b6636:
    xorl %r9d, %r9d
    movq %r9, %rsi
    jmp L_f109_b6642
L_f109_b6637:
    testq %r11, %r11
    jne L_f109_b6640
L_f109_b6639:
    movl $1, %r9d
    movq %r9, %rsi
L_f109_b6642:
    movq %rsi, %rdi
L_f109_b6643:
    testq %rdi, %rdi
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f109_b6646
    jmp L_f109_b6645
L_f109_b6644:
    movq -760(%rbp), %rax
    testq %rax, %rax
    sete %al
    movzbq %al, %r9
    xorl %r10d, %r10d
    testq %r9, %r9
    je L_f109_b6644_else
    jmp L_f109_b6668
L_f109_b6644_else:
    movq %r10, %r8
    jmp L_f109_b6669
L_f109_b6645:
    movl $1, %r9d
    movq %r9, %rbx
    jmp L_f109_b6647
L_f109_b6646:
    movq -760(%rbp), %rbx
L_f109_b6647:
    leaq -176(%rbp), %r13
    leaq -248(%rbp), %r15
    movq 8(%r13), %r9
    testq %r9, %r9
    jbe L_f109_b6655
    jmp L_f109_b6649
L_f109_b6651:
    xorl %r9d, %r9d
    movq %r9, %r10
    jmp L_f109_b6654
L_f109_b6652:
    movq (%r13), %r9
    movq 8(%r13), %r11
    movb $0, (%r9,%r11,1)
    movq 8(%r13), %r9
    addq $1, %r9
    movq %r9, 8(%r13)
    movq (%r13), %r9
    movq 8(%r13), %r11
    movb $0, (%r9,%r11,1)
    movl $1, %r9d
    movq %r9, %r10
L_f109_b6654:
    jmp L_f109_b6656
L_f109_b6655:
L_f109_b6656:
    movq (%r15), %rax
    movq %rax, -784(%rbp)
    movq 8(%r15), %r15
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f109_b6659
L_f109_b6658:
    xorl %r9d, %r9d
    movq %r9, %r10
    jmp L_f109_b6664
L_f109_b6659:
    testq %r15, %r15
    ja L_f109_b6661
L_f109_b6662:
L_f109_b6663:
    movq (%r13), %r9
    movq 8(%r13), %r11
    movb $0, (%r9,%r11,1)
    movl $1, %r9d
    movq %r9, %r10
L_f109_b6664:
    addq $1, %r12
    movslq %r12d, %r14
    leaq -248(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    movq %rbx, -760(%rbp)
    jmp L_f109_b6600
L_f109_b6669:
    testq %r8, %r8
    jne L_f109_b6670
L_f109_b6671:
L_f109_b6672:
    leaq -336(%rbp), %rbx
    leaq -120(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -352(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -176(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -384(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -384(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    ja L_f109_b6673
L_f109_b6674:
L_f109_b6675:
    leaq -384(%rbp), %r8
    movq 24(%r8), %rbx
L_f109_b6676:
    leaq -176(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f109_b6677:
L_f109_b6678:
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f109_b6679
L_f109_b6581:
    movq %r13, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f109_b6584
    jmp L_f109_b6583
L_f109_b6594:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f109_b6596
L_f109_b6603:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r9
    movslq %r9d, %r9
    cmpq %r9, %r12
    setge %al
    movzbq %al, %r10
    movq %r10, %r11
    jmp L_f109_b6604
L_f109_b6606:
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -752(%rbp)
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %rbx
    leaq -536(%rbp), %r13
    movq %r13, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f109_b6610
    jmp L_f109_b6609
L_f109_b6612:
    movq (%r13), %r9
    movq 8(%r13), %r11
    movq %r9, %rax
    addq %r11, %rax
    movq %rax, -768(%rbp)
    movq -768(%rbp), %rdi
    movq -752(%rbp), %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r9
    movq 8(%r13), %r9
    addq %rbx, %r9
    movq %r9, 8(%r13)
    jmp L_f109_b6614
L_f109_b6640:
    movq %r10, %rdi
    movq %rbx, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movq %r11, %rsi
    jmp L_f109_b6642
L_f109_b6649:
    movq %r13, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f109_b6652
    jmp L_f109_b6651
L_f109_b6661:
    movq (%r13), %r9
    movq 8(%r13), %r11
    movq %r9, %rax
    addq %r11, %rax
    movq %rax, -800(%rbp)
    movq -800(%rbp), %rdi
    movq -784(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r9
    movq 8(%r13), %r9
    addq %r15, %r9
    movq %r9, 8(%r13)
    jmp L_f109_b6663
L_f109_b6668:
    leaq -288(%rbp), %r10
    leaq L_str_76(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r11
    movl $12, %r9d
    movq %r9, %rcx
    movq %rcx, (%r11)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r9
    movq %r9, %r8
    jmp L_f109_b6669
L_f109_b6670:
    leaq -176(%rbp), %r10
    leaq -304(%rbp), %r11
    leaq L_str_77(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    jmp L_f109_b6672
L_f109_b6673:
    movq -384(%rbp), %r10
    leaq -384(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_write_stdout
    movq %rax, %r8
    jmp L_f109_b6675
L_f109_b6679:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_run
.p2align 4
won_cmd_run:
    pushq %rbp
    movq %rsp, %rbp
    subq $1152, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1144(%rbp)
L_f110_b6813:
    leaq -72(%rbp), %r12
    leaq -88(%rbp), %r8
    leaq L_str_78(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $12, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -616(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -640(%rbp), %r13
    movq -616(%rbp), %r14
    leaq -616(%rbp), %r8
    movq 8(%r8), %r15
    leaq -680(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -704(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -704(%rbp), %rbx
    movq %rbx, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f110_b6818
L_f110_b6817:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f110_b6823
L_f110_b6818:
    testq %r15, %r15
    jbe L_f110_b6821
L_f110_b6820:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r15, %r8
    movq %r8, 8(%rbx)
    jmp L_f110_b6822
L_f110_b6821:
L_f110_b6822:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f110_b6823:
    leaq -704(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r12, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %ebx
    movq -1144(%rbp), %rax
    movslq %eax, %rax
    movq %rax, %r9
    cmpq $3, %r9
    jl L_f110_b6863
L_f110_b6833:
    leaq -144(%rbp), %r12
    leaq -792(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -816(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movl $2, %r9d
    movslq %r8d, %r8
    cmpq %r8, %r9
    jl L_f110_b6838
L_f110_b6837:
    leaq -816(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f110_b6862
L_f110_b6838:
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, %r14
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r15
    leaq -816(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f110_b6842
L_f110_b6841:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f110_b6847
L_f110_b6842:
    testq %r15, %r15
    jbe L_f110_b6845
L_f110_b6844:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f110_b6846
L_f110_b6845:
L_f110_b6846:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f110_b6847:
    leaq -816(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f110_b6862:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, %r12
    jmp L_f110_b6864
L_f110_b6863:
    movq %rbx, %r12
L_f110_b6864:
    leaq -168(%rbp), %rbx
    leaq -184(%rbp), %r8
    leaq L_str_79(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $8, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -904(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -912(%rbp), %r8
    movq $0, (%r8)
    movq -904(%rbp), %r10
    leaq -904(%rbp), %r8
    movq 8(%r8), %r11
    leaq -912(%rbp), %r13
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fs_temp_path
    movq %rax, %r14
    testq %r14, %r14
    jne L_f110_b6867
L_f110_b6866:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %r9
    movq $0, (%r9)
    jmp L_f110_b6893
L_f110_b6867:
    leaq -976(%rbp), %rax
    movq %rax, -1152(%rbp)
    movq -912(%rbp), %r15
    leaq -1048(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1072(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1072(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f110_b6872
L_f110_b6871:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f110_b6877
L_f110_b6872:
    testq %r15, %r15
    jbe L_f110_b6875
L_f110_b6874:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f110_b6876
L_f110_b6875:
L_f110_b6876:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f110_b6877:
    leaq -1072(%rbp), %r8
    movq -1152(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1000(%rbp), %r8
    movq %r8, %rdi
    movq -1152(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    leaq -1000(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f110_b6892:
L_f110_b6893:
    leaq -208(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -240(%rbp), %rbx
    movq %rbx, %rdi
    call won_resolve_wonc
    leaq -264(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -296(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -320(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -320(%rbp), %r10
    leaq -344(%rbp), %r11
    leaq L_str_80(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -320(%rbp), %r10
    leaq -360(%rbp), %r11
    leaq L_str_81(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -320(%rbp), %r10
    leaq -208(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -320(%rbp), %r10
    leaq -112(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -392(%rbp), %rbx
    leaq -264(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -408(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -320(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -440(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -440(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    je L_f110_b6897
L_f110_b6896:
    leaq -440(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f110_b6900
    jmp L_f110_b6899
L_f110_b6897:
L_f110_b6898:
    leaq -464(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -488(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -528(%rbp), %rbx
    leaq -208(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -544(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -488(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -576(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -576(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f110_b6911
    jmp L_f110_b6910
L_f110_b6899:
    movq -440(%rbp), %r10
    leaq -440(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_write_stdout
    movq %rax, %r8
    jmp L_f110_b6901
L_f110_b6900:
L_f110_b6901:
    leaq -440(%rbp), %r8
    movq 24(%r8), %rbx
L_f110_b6902:
    leaq -320(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6903:
L_f110_b6904:
    leaq -264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6905:
L_f110_b6906:
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6907:
    testq %r12, %r12
    je L_f110_b6909
L_f110_b6908:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6909:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f110_b6910:
    movq -576(%rbp), %r10
    leaq -576(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_write_stdout
    movq %rax, %r8
    jmp L_f110_b6912
L_f110_b6911:
L_f110_b6912:
    leaq -208(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -592(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__remove
    movq %rax, %r8
    leaq -576(%rbp), %r8
    movq 24(%r8), %rbx
L_f110_b6913:
    leaq -488(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6914:
L_f110_b6915:
    leaq -320(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6916:
L_f110_b6917:
    leaq -264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6918:
L_f110_b6919:
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6920:
    testq %r12, %r12
    je L_f110_b6922
L_f110_b6921:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f110_b6922:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_test
.p2align 4
won_cmd_test:
    pushq %rbp
    movq %rsp, %rbp
    subq $1408, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %rdi, %rbx
L_f111_b753:
    leaq -64(%rbp), %r12
    leaq -80(%rbp), %r10
    leaq L_str_82(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -104(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r12d
    movslq %ebx, %r9
    cmpq $3, %r9
    jge L_f111_b754
L_f111_b755:
    movq %r12, %r13
L_f111_b756:
    leaq -104(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -152(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f111_b760
L_f111_b759:
    movq %rbx, %rdi
    call won_cmd_run
    movq %rax, %r12
    testq %r13, %r13
    je L_f111_b763
    jmp L_f111_b762
L_f111_b760:
    leaq -176(%rbp), %r14
    leaq -104(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -192(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r14, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -216(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -224(%rbp)
    leaq -216(%rbp), %r10
    leaq -240(%rbp), %r11
    leaq L_str_83(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_contains
    movq %rax, %r8
    testq %r8, %r8
    jne L_f111_b764
L_f111_b765:
    leaq -264(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -288(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -296(%rbp)
    xorl %r8d, %r8d
    movq %r8, -304(%rbp)
    xorl %r8d, %r8d
    movq %r8, -312(%rbp)
    jmp L_f111_b771
L_f111_b768:
    testq %r13, %r13
    je L_f111_b770
    jmp L_f111_b769
.p2align 5
L_f111_b771:
    movq -312(%rbp), %r8
    leaq -216(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f111_b773
L_f111_b772:
    movq -312(%rbp), %r8
    movq %r8, -320(%rbp)
    jmp L_f111_b774
L_f111_b773:
    movq -304(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b807
    jmp L_f111_b806
.p2align 5
L_f111_b774:
    movq -320(%rbp), %r8
    leaq -216(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f111_b776
L_f111_b775:
    movq -216(%rbp), %r9
    movq -320(%rbp), %r8
    movzbq (%r9,%r8,1), %r8
    cmpq $10, %r8
    jne L_f111_b778
    jmp L_f111_b777
.p2align 5
L_f111_b776:
    leaq -352(%rbp), %r12
    movq -216(%rbp), %r9
    movq -312(%rbp), %r8
    movq %r9, %r10
    addq %r8, %r10
    movq -320(%rbp), %r9
    movq %r9, %r11
    subq %r8, %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -376(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -384(%rbp)
    leaq -408(%rbp), %r12
    leaq -376(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -432(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -440(%rbp)
    xorl %r8d, %r8d
    movq %r8, -448(%rbp)
    xorl %r8d, %r8d
    movq %r8, -456(%rbp)
    leaq -432(%rbp), %r10
    leaq -472(%rbp), %r11
    leaq L_str_84(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f111_b781
    jmp L_f111_b780
L_f111_b777:
    jmp L_f111_b776
L_f111_b778:
    movq -320(%rbp), %r8
    addq $1, %r8
    movq %r8, -320(%rbp)
    jmp L_f111_b774
L_f111_b780:
    movl $3, %r8d
    movq %r8, -448(%rbp)
    movl $1, %r8d
    movq %r8, -456(%rbp)
.p2align 5
L_f111_b782:
    movq -456(%rbp), %r8
    testq %r8, %r8
    je L_f111_b787
    jmp L_f111_b786
L_f111_b783:
    movl $7, %r8d
    movq %r8, -448(%rbp)
    movl $1, %r8d
    movq %r8, -456(%rbp)
    jmp L_f111_b785
L_f111_b784:
L_f111_b785:
    jmp L_f111_b782
L_f111_b786:
    movq -448(%rbp), %r8
    movq %r8, -496(%rbp)
    jmp L_f111_b789
L_f111_b787:
.p2align 5
L_f111_b788:
    movq -320(%rbp), %r8
    addq $1, %r8
    movq %r8, -312(%rbp)
    movq -440(%rbp), %r8
    testq %r8, %r8
    je L_f111_b803
    jmp L_f111_b802
.p2align 5
L_f111_b789:
    movq -496(%rbp), %r8
    leaq -432(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f111_b791
L_f111_b790:
    xorl %r8d, %r8d
    movq %r8, -504(%rbp)
    movq -432(%rbp), %r9
    movq -496(%rbp), %r8
    movzbq (%r9,%r8,1), %r8
    movq %r8, -504(%rbp)
    movzbq %r8b, %r8
    cmpq $40, %r8
    sete %al
    movzbq %al, %r10
    movl $1, %r8d
    testq %r10, %r10
    je L_f111_b792
    movq %r8, %r9
    jmp L_f111_b793
.p2align 5
L_f111_b791:
    movq -496(%rbp), %r8
    movq -448(%rbp), %r10
    cmpq %r10, %r8
    jbe L_f111_b798
    jmp L_f111_b797
L_f111_b792:
    movq -504(%rbp), %r8
    movzbq %r8b, %r8
    cmpq $32, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %r9
L_f111_b793:
    testq %r9, %r9
    je L_f111_b795
L_f111_b794:
    jmp L_f111_b791
L_f111_b795:
    movq -496(%rbp), %r8
    addq $1, %r8
    movq %r8, -496(%rbp)
    jmp L_f111_b789
L_f111_b798:
L_f111_b799:
    jmp L_f111_b788
L_f111_b803:
    movq -384(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b804
L_f111_b805:
    jmp L_f111_b771
L_f111_b806:
    movq %rbx, %rdi
    call won_cmd_run
    movq %rax, %r12
    movq -296(%rbp), %r8
    testq %r8, %r8
    je L_f111_b810
    jmp L_f111_b809
L_f111_b807:
    leaq -664(%rbp), %rbx
    leaq -216(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -680(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -704(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -712(%rbp)
    leaq -704(%rbp), %r10
    leaq -728(%rbp), %r11
    leaq L_str_89(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $19, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -744(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -760(%rbp), %r11
    leaq L_str_90(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $23, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    movq -304(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_91(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $33, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -800(%rbp), %rbx
    leaq -816(%rbp), %r10
    leaq L_str_92(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__temp_path
    leaq -840(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -848(%rbp)
    leaq -840(%rbp), %r10
    leaq -864(%rbp), %r11
    leaq L_str_93(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -840(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -880(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -704(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -896(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -928(%rbp), %rbx
    leaq -944(%rbp), %r10
    leaq L_str_94(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__temp_path
    leaq -968(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -976(%rbp)
    leaq -1000(%rbp), %rbx
    movq %rbx, %rdi
    call won_resolve_wonc
    leaq -1024(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1032(%rbp)
    leaq -1056(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1080(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1088(%rbp)
    leaq -1080(%rbp), %r10
    leaq -1104(%rbp), %r11
    leaq L_str_95(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -1080(%rbp), %r10
    leaq -1120(%rbp), %r11
    leaq L_str_96(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -1080(%rbp), %r10
    leaq -968(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -1080(%rbp), %r10
    leaq -840(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -1152(%rbp), %rbx
    leaq -1024(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1168(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1080(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -1200(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -1200(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    je L_f111_b816
    jmp L_f111_b815
L_f111_b810:
    movq -224(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b811
L_f111_b812:
    testq %r13, %r13
    je L_f111_b814
    jmp L_f111_b813
L_f111_b815:
    leaq -1200(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    ja L_f111_b818
L_f111_b819:
L_f111_b820:
    leaq -840(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1216(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__remove
    movq %rax, %r8
    leaq -1200(%rbp), %r8
    movq 24(%r8), %rbx
    movq -1088(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b821
L_f111_b822:
    movq -1032(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b823
L_f111_b824:
    movq -976(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b825
L_f111_b826:
    movq -848(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b827
L_f111_b828:
    movq -712(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b829
L_f111_b830:
    movq -296(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b831
L_f111_b832:
    movq -224(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b833
L_f111_b834:
    testq %r13, %r13
    je L_f111_b836
    jmp L_f111_b835
L_f111_b838:
L_f111_b839:
    leaq -840(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1376(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__remove
    movq %rax, %r8
    leaq -968(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1400(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__remove
    movq %rax, %r8
    leaq -1360(%rbp), %r8
    movq 24(%r8), %rbx
    movq -1280(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b840
L_f111_b841:
    movq -1088(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b842
L_f111_b843:
    movq -1032(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b844
L_f111_b845:
    movq -976(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b846
L_f111_b847:
    movq -848(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b848
L_f111_b849:
    movq -712(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b850
L_f111_b851:
    movq -296(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b852
L_f111_b853:
    movq -224(%rbp), %r8
    testq %r8, %r8
    jne L_f111_b854
L_f111_b855:
    testq %r13, %r13
    je L_f111_b857
    jmp L_f111_b856
L_f111_b754:
    leaq -136(%rbp), %r13
    movq %r13, %rdi
    movl $2, %esi
    call won_arg_str
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -104(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, %r13
    jmp L_f111_b756
L_f111_b762:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f111_b763:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret
L_f111_b764:
    movq %rbx, %rdi
    call won_cmd_run
    movq %rax, %r12
    movq -224(%rbp), %r8
    testq %r8, %r8
    je L_f111_b768
L_f111_b767:
    xorl %r8d, %r8d
    movq %r8, -224(%rbp)
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b768
L_f111_b769:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f111_b770:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret
L_f111_b781:
    leaq -432(%rbp), %r10
    leaq -488(%rbp), %r11
    leaq L_str_85(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f111_b784
    jmp L_f111_b783
L_f111_b797:
    leaq -528(%rbp), %r12
    movq -432(%rbp), %r9
    movq -448(%rbp), %r8
    movq %r9, %r10
    addq %r8, %r10
    movq -496(%rbp), %r9
    movq %r9, %r11
    subq %r8, %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -552(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -288(%rbp), %r10
    leaq -576(%rbp), %r11
    leaq L_str_86(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -288(%rbp), %r10
    leaq -552(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -592(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -288(%rbp), %r10
    leaq -608(%rbp), %r11
    leaq L_str_87(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $23, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -288(%rbp), %r10
    leaq -552(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -624(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -288(%rbp), %r10
    leaq -640(%rbp), %r11
    leaq L_str_88(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    movq -304(%rbp), %r8
    addq $1, %r8
    movq %r8, -304(%rbp)
    leaq -552(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b799
L_f111_b802:
    xorl %r8d, %r8d
    movq %r8, -440(%rbp)
    leaq -432(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b803
L_f111_b804:
    xorl %r8d, %r8d
    movq %r8, -384(%rbp)
    leaq -376(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b805
L_f111_b809:
    xorl %r8d, %r8d
    movq %r8, -296(%rbp)
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b810
L_f111_b811:
    xorl %r8d, %r8d
    movq %r8, -224(%rbp)
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b812
L_f111_b813:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f111_b814:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret
L_f111_b816:
    leaq -1248(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1272(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1280(%rbp)
    leaq -1312(%rbp), %rbx
    leaq -968(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1328(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1272(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -1360(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -1360(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f111_b838
    jmp L_f111_b837
L_f111_b818:
    movq -1200(%rbp), %r10
    leaq -1200(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_write_stdout
    movq %rax, %r8
    jmp L_f111_b820
L_f111_b821:
    xorl %r8d, %r8d
    movq %r8, -1088(%rbp)
    leaq -1080(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b822
L_f111_b823:
    xorl %r8d, %r8d
    movq %r8, -1032(%rbp)
    leaq -1024(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b824
L_f111_b825:
    xorl %r8d, %r8d
    movq %r8, -976(%rbp)
    leaq -968(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b826
L_f111_b827:
    xorl %r8d, %r8d
    movq %r8, -848(%rbp)
    leaq -840(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b828
L_f111_b829:
    xorl %r8d, %r8d
    movq %r8, -712(%rbp)
    leaq -704(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b830
L_f111_b831:
    xorl %r8d, %r8d
    movq %r8, -296(%rbp)
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b832
L_f111_b833:
    xorl %r8d, %r8d
    movq %r8, -224(%rbp)
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b834
L_f111_b835:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f111_b836:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret
L_f111_b837:
    movq -1360(%rbp), %r10
    leaq -1360(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_write_stdout
    movq %rax, %r8
    jmp L_f111_b839
L_f111_b840:
    xorl %r8d, %r8d
    movq %r8, -1280(%rbp)
    leaq -1272(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b841
L_f111_b842:
    xorl %r8d, %r8d
    movq %r8, -1088(%rbp)
    leaq -1080(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b843
L_f111_b844:
    xorl %r8d, %r8d
    movq %r8, -1032(%rbp)
    leaq -1024(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b845
L_f111_b846:
    xorl %r8d, %r8d
    movq %r8, -976(%rbp)
    leaq -968(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b847
L_f111_b848:
    xorl %r8d, %r8d
    movq %r8, -848(%rbp)
    leaq -840(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b849
L_f111_b850:
    xorl %r8d, %r8d
    movq %r8, -712(%rbp)
    leaq -704(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b851
L_f111_b852:
    xorl %r8d, %r8d
    movq %r8, -296(%rbp)
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b853
L_f111_b854:
    xorl %r8d, %r8d
    movq %r8, -224(%rbp)
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f111_b855
L_f111_b856:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f111_b857:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_format_won_source
.p2align 4
won_format_won_source:
    pushq %rbp
    movq %rsp, %rbp
    subq $480, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -384(%rbp)
    movq %rsi, %r12
L_f112_b7364:
    leaq -72(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -96(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -152(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    xorl %r9d, %r9d
    movq %r8, %r13
    movq %r9, %r14
.p2align 5
L_f112_b7365:
    movq 8(%r12), %r8
    cmpq %r8, %r14
    ja L_f112_b7367
L_f112_b7366:
    movl $10, %r8d
    movq 8(%r12), %r9
    cmpq %r9, %r14
    jae L_f112_b7369
    jmp L_f112_b7368
L_f112_b7367:
    jmp L_f112_b7436
L_f112_b7368:
    movq (%r12), %r9
    movzbq (%r9,%r14,1), %r10
    movq %r10, %rbx
    jmp L_f112_b7370
L_f112_b7369:
    movq %r8, %rbx
L_f112_b7370:
    movq %rbx, %rax
    movzbq %al, %rax
    movq %rax, -400(%rbp)
    movq -400(%rbp), %rax
    cmpq $13, %rax
    jne L_f112_b7372
L_f112_b7371:
    addq $1, %r14
    jmp L_f112_b7365
L_f112_b7372:
    movq -400(%rbp), %rax
    cmpq $10, %rax
    sete %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f112_b7374
    movq %r8, %r10
    jmp L_f112_b7375
L_f112_b7374:
    movq 8(%r12), %r8
    cmpq %r8, %r14
    sete %al
    movzbq %al, %r9
    movq %r9, %r10
L_f112_b7375:
    testq %r10, %r10
    je L_f112_b7377
L_f112_b7376:
    leaq -152(%rbp), %r8
    movq 8(%r8), %r9
    movq %r9, %r15
    jmp L_f112_b7379
L_f112_b7377:
    movq -400(%rbp), %rax
    cmpq $9, %rax
    sete %al
    movzbq %al, %r9
    xorl %r8d, %r8d
    testq %r9, %r9
    je L_f112_b7377_else
    jmp L_f112_b7413
L_f112_b7377_else:
    movq %r8, -392(%rbp)
    jmp L_f112_b7414
.p2align 5
L_f112_b7378:
    leaq 1(%r14), %r9
    movq %r9, %r14
    jmp L_f112_b7365
.p2align 5
L_f112_b7379:
    testq %r15, %r15
    jbe L_f112_b7381
L_f112_b7380:
    movq -152(%rbp), %rdi
    leaq -1(%r15), %rsi
    movzbq (%rdi,%rsi,1), %r11
    movzbq %r11b, %r8
    cmpq $32, %r8
    sete %al
    movzbq %al, %rdi
    movl $1, %r11d
    testq %rdi, %rdi
    je L_f112_b7382
    movq %r11, %r9
    jmp L_f112_b7383
.p2align 5
L_f112_b7381:
    movq 8(%r12), %r11
    cmpq %r11, %r14
    setb %al
    movzbq %al, %rdi
    movl $1, %r11d
    testq %rdi, %rdi
    je L_f112_b7387
    movq %r11, %r10
    jmp L_f112_b7388
L_f112_b7382:
    cmpq $9, %r8
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r9
L_f112_b7383:
    testq %r9, %r9
    je L_f112_b7385
L_f112_b7384:
    subq $1, %r15
    jmp L_f112_b7379
L_f112_b7385:
    jmp L_f112_b7381
L_f112_b7387:
    testq %r15, %r15
    seta %al
    movzbq %al, %r9
    movq %r9, %r10
L_f112_b7388:
    testq %r10, %r10
    je L_f112_b7390
L_f112_b7389:
    testq %r15, %r15
    jbe L_f112_b7406
    jmp L_f112_b7397
L_f112_b7390:
.p2align 5
L_f112_b7391:
    leaq -152(%rbp), %r8
    leaq 8(%r8), %r10
    movq $0, (%r10)
    movq 16(%r8), %r9
    testq %r9, %r9
    jbe L_f112_b7394
L_f112_b7393:
    movq (%r8), %r9
    movb $0, (%r9)
    jmp L_f112_b7395
L_f112_b7394:
L_f112_b7395:
    movl $1, %r8d
    movq %r8, %r13
    jmp L_f112_b7378
L_f112_b7399:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f112_b7405
L_f112_b7400:
    testq %r15, %r15
    ja L_f112_b7402
L_f112_b7403:
L_f112_b7404:
    movq -408(%rbp), %rax
    movq (%rax), %r8
    movq -408(%rbp), %rax
    movq 8(%rax), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f112_b7405:
    jmp L_f112_b7407
L_f112_b7406:
L_f112_b7407:
    leaq -96(%rbp), %rax
    movq %rax, -424(%rbp)
    movq -424(%rbp), %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f112_b7410
L_f112_b7409:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f112_b7412
L_f112_b7410:
    movq -424(%rbp), %rax
    movq (%rax), %r8
    movq -424(%rbp), %rax
    movq 8(%rax), %r10
    movb $10, (%r8,%r10,1)
    movq -424(%rbp), %rax
    movq 8(%rax), %r8
    addq $1, %r8
    movq -424(%rbp), %rax
    movq %r8, 8(%rax)
    movq -424(%rbp), %rax
    movq (%rax), %r8
    movq -424(%rbp), %rax
    movq 8(%rax), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f112_b7412:
    jmp L_f112_b7391
L_f112_b7413:
    movq %r13, -392(%rbp)
L_f112_b7414:
    movq -392(%rbp), %rax
    testq %rax, %rax
    je L_f112_b7426
    jmp L_f112_b7415
L_f112_b7418:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f112_b7424
L_f112_b7419:
    movq -456(%rbp), %rax
    testq %rax, %rax
    ja L_f112_b7421
L_f112_b7422:
L_f112_b7423:
    movq -440(%rbp), %rax
    movq (%rax), %r8
    movq -440(%rbp), %rax
    movq 8(%rax), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f112_b7424:
    jmp L_f112_b7427
L_f112_b7426:
    movq -400(%rbp), %rax
    cmpq $32, %rax
    je L_f112_b7429
    jmp L_f112_b7428
.p2align 5
L_f112_b7427:
    jmp L_f112_b7378
L_f112_b7428:
    xorl %r8d, %r8d
    movq %r8, -464(%rbp)
    jmp L_f112_b7430
L_f112_b7429:
    movq %r13, -464(%rbp)
L_f112_b7430:
    leaq -152(%rbp), %rax
    movq %rax, -472(%rbp)
    movq -472(%rbp), %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f112_b7433
L_f112_b7432:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f112_b7435
L_f112_b7433:
    movq -472(%rbp), %rax
    movq (%rax), %r8
    movq -472(%rbp), %rax
    movq 8(%rax), %r10
    movq %rbx, %rcx
    movb %cl, (%r8,%r10,1)
    movq -472(%rbp), %rax
    movq 8(%rax), %r8
    addq $1, %r8
    movq -472(%rbp), %rax
    movq %r8, 8(%rax)
    movq -472(%rbp), %rax
    movq (%rax), %r8
    movq -472(%rbp), %rax
    movq 8(%rax), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f112_b7435:
    movq -464(%rbp), %r13
    jmp L_f112_b7427
.p2align 5
L_f112_b7436:
    leaq -96(%rbp), %r10
    movq 8(%r10), %r11
    cmpq $2, %r11
    jb L_f112_b7438
L_f112_b7437:
    movq -96(%rbp), %r11
    leaq -96(%rbp), %r10
    movq 8(%r10), %rdi
    subq $1, %rdi
    movzbq (%r11,%rdi,1), %r10
    movq -96(%rbp), %rdi
    leaq -96(%rbp), %r11
    movq 8(%r11), %rsi
    subq $2, %rsi
    movzbq (%rdi,%rsi,1), %r8
    movzbq %r10b, %r10
    cmpq $10, %r10
    sete %al
    movzbq %al, %rdi
    xorl %r10d, %r10d
    testq %rdi, %rdi
    je L_f112_b7437_else
    jmp L_f112_b7439
L_f112_b7437_else:
    movq %r10, %r9
    jmp L_f112_b7440
.p2align 5
L_f112_b7438:
    leaq -96(%rbp), %r10
    movq -384(%rbp), %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -152(%rbp), %rbx
    movq 16(%rbx), %r10
    testq %r10, %r10
    jbe L_f112_b7447
    jmp L_f112_b7446
L_f112_b7439:
    movzbq %r8b, %r10
    cmpq $10, %r10
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r9
L_f112_b7440:
    testq %r9, %r9
    je L_f112_b7442
L_f112_b7441:
    leaq -96(%rbp), %r10
    movq 8(%r10), %r11
    subq $1, %r11
    leaq -96(%rbp), %r10
    movq %r11, 8(%r10)
    jmp L_f112_b7436
L_f112_b7442:
    jmp L_f112_b7438
L_f112_b7447:
    jmp L_f112_b7448
L_f112_b7397:
    leaq -96(%rbp), %rax
    movq %rax, -408(%rbp)
    movq -152(%rbp), %rax
    movq %rax, -416(%rbp)
    movq -408(%rbp), %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f112_b7400
    jmp L_f112_b7399
L_f112_b7402:
    movq -408(%rbp), %rax
    movq (%rax), %r8
    movq -408(%rbp), %rax
    movq 8(%rax), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -416(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq -408(%rbp), %rax
    movq 8(%rax), %r8
    addq %r15, %r8
    movq -408(%rbp), %rax
    movq %r8, 8(%rax)
    jmp L_f112_b7404
L_f112_b7415:
    leaq -152(%rbp), %rax
    movq %rax, -440(%rbp)
    leaq -216(%rbp), %r8
    leaq L_str_97(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $4, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -312(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -312(%rbp), %rax
    movq %rax, -448(%rbp)
    leaq -312(%rbp), %r8
    movq 8(%r8), %rax
    movq %rax, -456(%rbp)
    movq -440(%rbp), %rdi
    movq -456(%rbp), %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f112_b7419
    jmp L_f112_b7418
L_f112_b7421:
    movq -440(%rbp), %rax
    movq (%rax), %r8
    movq -440(%rbp), %rax
    movq 8(%rax), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -448(%rbp), %rsi
    movq -456(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq -440(%rbp), %rax
    movq 8(%rax), %r8
    addq -456(%rbp), %r8
    movq -440(%rbp), %rax
    movq %r8, 8(%rax)
    jmp L_f112_b7423
L_f112_b7446:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %rbx
    movq $0, (%rbx)
L_f112_b7448:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_fmt
.p2align 4
won_cmd_fmt:
    pushq %rbp
    movq %rsp, %rbp
    subq $880, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
L_f113_b7711:
    leaq -64(%rbp), %r10
    leaq L_str_98(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, -824(%rbp)
    leaq -96(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -120(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -856(%rbp)
    movl $2, %r8d
    movq %rbx, %rax
    movslq %eax, %rax
    movq %rax, -848(%rbp)
    movq %r8, %r14
.p2align 5
L_f113_b7712:
    movslq %r14d, %r15
    cmpq -848(%rbp), %r15
    setl %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f113_b7712_else
    jmp L_f113_b7713
L_f113_b7712_else:
    movq -856(%rbp), %rax
    movq %rax, -864(%rbp)
    jmp L_f113_b7756
L_f113_b7713:
    leaq -160(%rbp), %rbx
    leaq -640(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -664(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r15, %r15
    setl %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f113_b7715
    movq %r8, %r10
L_f113_b7716:
    testq %r10, %r10
    je L_f113_b7718
L_f113_b7717:
    leaq -664(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f113_b7742
L_f113_b7721:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f113_b7727
L_f113_b7722:
    testq %r12, %r12
    ja L_f113_b7724
L_f113_b7725:
L_f113_b7726:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f113_b7727:
    leaq -664(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f113_b7742:
    leaq -184(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -184(%rbp), %r8
    leaq -208(%rbp), %r9
    leaq L_str_99(%rip), %r10
    movq %r10, %rcx
    movq %rcx, (%r9)
    leaq 8(%r9), %r11
    movl $2, %r10d
    movq %r10, %rcx
    movq %rcx, (%r11)
    leaq -760(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -760(%rbp), %r9
    movq 8(%r9), %r10
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jbe L_f113_b7745
L_f113_b7744:
    xorl %r9d, %r9d
    movq %r9, %r11
    jmp L_f113_b7755
L_f113_b7745:
    movq (%r8), %rbx
    movq -760(%rbp), %r12
    cmpq %r10, %r10
    je L_f113_b7749
L_f113_b7748:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f113_b7754
L_f113_b7749:
    testq %r10, %r10
    jne L_f113_b7752
L_f113_b7751:
    movl $1, %r8d
    movq %r8, %r9
L_f113_b7754:
    movq %r9, %r11
L_f113_b7755:
    testq %r11, %r11
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f113_b7758
    jmp L_f113_b7757
.p2align 5
L_f113_b7756:
    leaq -120(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jne L_f113_b7777
    jmp L_f113_b7776
L_f113_b7757:
    leaq -184(%rbp), %rax
    movq %rax, -832(%rbp)
    leaq -120(%rbp), %rax
    movq %rax, -840(%rbp)
    movq -840(%rbp), %rax
    movq 16(%rax), %r8
    testq %r8, %r8
    ja L_f113_b7762
L_f113_b7763:
L_f113_b7764:
    leaq -120(%rbp), %r8
    movq %r8, %rdi
    movq -832(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -864(%rbp)
    jmp L_f113_b7756
L_f113_b7776:
    leaq -224(%rbp), %r8
    leaq L_str_100(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $32, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -864(%rbp), %rax
    testq %rax, %rax
    je L_f113_b7780
    jmp L_f113_b7779
L_f113_b7777:
    leaq -248(%rbp), %r12
    leaq -120(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -264(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -288(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -320(%rbp), %r12
    leaq -288(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won_format_won_source
    leaq -344(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -288(%rbp), %r10
    leaq -344(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -368(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    movq -824(%rbp), %rax
    testq %rax, %rax
    je L_f113_b7782
L_f113_b7781:
    testq %r8, %r8
    je L_f113_b7785
    jmp L_f113_b7784
L_f113_b7782:
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f113_b7800
    jmp L_f113_b7799
L_f113_b7785:
L_f113_b7786:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_103(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $23, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -120(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_104(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
L_f113_b7793:
    leaq -344(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7794:
L_f113_b7795:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7796:
    movq -864(%rbp), %rax
    testq %rax, %rax
    je L_f113_b7798
    jmp L_f113_b7797
L_f113_b7800:
L_f113_b7801:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_105(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $19, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -120(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
L_f113_b7802:
    leaq -344(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7803:
L_f113_b7804:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7805:
    movq -864(%rbp), %rax
    testq %rax, %rax
    je L_f113_b7807
    jmp L_f113_b7806
L_f113_b7715:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movslq %r8d, %r8
    cmpq %r8, %r15
    setge %al
    movzbq %al, %r9
    movq %r9, %r10
    jmp L_f113_b7716
L_f113_b7718:
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -872(%rbp)
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r12
    leaq -664(%rbp), %r13
    movq %r13, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f113_b7722
    jmp L_f113_b7721
L_f113_b7724:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -872(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r12, %r8
    movq %r8, 8(%r13)
    jmp L_f113_b7726
L_f113_b7752:
    movq %rbx, %rdi
    movq %r12, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r9
    jmp L_f113_b7754
L_f113_b7758:
    leaq 1(%r15), %r9
    movslq %r9d, %r14
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f113_b7712
L_f113_b7762:
    movq -840(%rbp), %rax
    movq (%rax), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq -840(%rbp), %rax
    movq $0, (%rax)
    movl $8, %r8d
    movq -840(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    movl $16, %r8d
    movq -840(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    jmp L_f113_b7764
L_f113_b7779:
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7780:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f113_b7784:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_101(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $13, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -120(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_102(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
    leaq -344(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    movq -864(%rbp), %rax
    testq %rax, %rax
    je L_f113_b7792
L_f113_b7791:
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7792:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f113_b7797:
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7798:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f113_b7799:
    leaq -120(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -456(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -344(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -472(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    jmp L_f113_b7801
L_f113_b7806:
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f113_b7807:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_explain_title
.p2align 4
won_explain_title:
    pushq %rbp
    movq %rsp, %rbp
    subq $976, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f114_b954:
    leaq -32(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -56(%rbp), %r12
    leaq -32(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -80(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -80(%rbp), %r10
    leaq -104(%rbp), %r11
    leaq L_str_106(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b956
L_f114_b955:
    leaq L_str_107(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $48, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b956:
    leaq -80(%rbp), %r10
    leaq -136(%rbp), %r11
    leaq L_str_108(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b961
L_f114_b960:
    leaq L_str_109(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $58, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b961:
    leaq -80(%rbp), %r10
    leaq -168(%rbp), %r11
    leaq L_str_110(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b966
L_f114_b965:
    leaq L_str_111(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $80, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b966:
    leaq -80(%rbp), %r10
    leaq -200(%rbp), %r11
    leaq L_str_112(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b971
L_f114_b970:
    leaq L_str_113(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b971:
    leaq -80(%rbp), %r10
    leaq -232(%rbp), %r11
    leaq L_str_114(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b976
L_f114_b975:
    leaq L_str_115(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $47, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b976:
    leaq -80(%rbp), %r10
    leaq -264(%rbp), %r11
    leaq L_str_116(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b981
L_f114_b980:
    leaq L_str_117(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $48, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b981:
    leaq -80(%rbp), %r10
    leaq -296(%rbp), %r11
    leaq L_str_118(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b986
L_f114_b985:
    leaq L_str_119(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $47, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b986:
    leaq -80(%rbp), %r10
    leaq -328(%rbp), %r11
    leaq L_str_120(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b991
L_f114_b990:
    leaq L_str_121(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $41, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b991:
    leaq -80(%rbp), %r10
    leaq -360(%rbp), %r11
    leaq L_str_122(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b996
L_f114_b995:
    leaq L_str_123(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $44, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b996:
    leaq -80(%rbp), %r10
    leaq -392(%rbp), %r11
    leaq L_str_124(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1001
L_f114_b1000:
    leaq L_str_125(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $27, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1001:
    leaq -80(%rbp), %r10
    leaq -424(%rbp), %r11
    leaq L_str_126(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1006
L_f114_b1005:
    leaq L_str_127(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $39, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1006:
L_f114_b1007:
    leaq -80(%rbp), %r10
    leaq -456(%rbp), %r11
    leaq L_str_128(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1011
L_f114_b1010:
    leaq L_str_129(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $32, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1013
L_f114_b1011:
L_f114_b1012:
    leaq -80(%rbp), %r10
    leaq -488(%rbp), %r11
    leaq L_str_130(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1016
    jmp L_f114_b1015
L_f114_b1013:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1014:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1015:
    leaq L_str_131(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $49, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1018
L_f114_b1016:
L_f114_b1017:
    leaq -80(%rbp), %r10
    leaq -520(%rbp), %r11
    leaq L_str_132(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1021
    jmp L_f114_b1020
L_f114_b1018:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1019:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1020:
    leaq L_str_133(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $57, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1023
L_f114_b1021:
L_f114_b1022:
    leaq -80(%rbp), %r10
    leaq -552(%rbp), %r11
    leaq L_str_134(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1026
    jmp L_f114_b1025
L_f114_b1023:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1024:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1025:
    leaq L_str_135(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $40, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1028
L_f114_b1026:
L_f114_b1027:
    leaq -80(%rbp), %r10
    leaq -584(%rbp), %r11
    leaq L_str_136(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1031
    jmp L_f114_b1030
L_f114_b1028:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1029:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1030:
    leaq L_str_137(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $36, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1033
L_f114_b1031:
L_f114_b1032:
    leaq -80(%rbp), %r10
    leaq -616(%rbp), %r11
    leaq L_str_138(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1036
    jmp L_f114_b1035
L_f114_b1033:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1034:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1035:
    leaq L_str_139(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $40, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1038
L_f114_b1036:
L_f114_b1037:
    leaq -80(%rbp), %r10
    leaq -648(%rbp), %r11
    leaq L_str_140(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1041
    jmp L_f114_b1040
L_f114_b1038:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1039:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1040:
    leaq L_str_141(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $45, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1043
L_f114_b1041:
L_f114_b1042:
    leaq -80(%rbp), %r10
    leaq -680(%rbp), %r11
    leaq L_str_142(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1046
    jmp L_f114_b1045
L_f114_b1043:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1044:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1045:
    leaq L_str_143(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $36, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1048
L_f114_b1046:
L_f114_b1047:
    leaq -80(%rbp), %r10
    leaq -712(%rbp), %r11
    leaq L_str_144(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1051
    jmp L_f114_b1050
L_f114_b1048:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1049:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1050:
    leaq L_str_145(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $31, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1053
L_f114_b1051:
L_f114_b1052:
    leaq -80(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_146(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1056
    jmp L_f114_b1055
L_f114_b1053:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1054:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1055:
    leaq L_str_147(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $36, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1058
L_f114_b1056:
L_f114_b1057:
    leaq -80(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_148(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1061
    jmp L_f114_b1060
L_f114_b1058:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1059:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1060:
    leaq L_str_149(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $52, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1063
L_f114_b1061:
L_f114_b1062:
    leaq -80(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_150(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1066
    jmp L_f114_b1065
L_f114_b1063:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1064:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1065:
    leaq L_str_151(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $47, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1068
L_f114_b1066:
L_f114_b1067:
    leaq -80(%rbp), %r10
    leaq -840(%rbp), %r11
    leaq L_str_152(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1071
    jmp L_f114_b1070
L_f114_b1068:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1069:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1070:
    leaq L_str_153(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $50, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1073
L_f114_b1071:
L_f114_b1072:
    leaq -80(%rbp), %r10
    leaq -872(%rbp), %r11
    leaq L_str_154(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1076
    jmp L_f114_b1075
L_f114_b1073:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1074:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1075:
    leaq L_str_155(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $38, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1078
L_f114_b1076:
L_f114_b1077:
    leaq -80(%rbp), %r10
    leaq -904(%rbp), %r11
    leaq L_str_156(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1081
    jmp L_f114_b1080
L_f114_b1078:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1079:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1080:
    leaq L_str_157(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $41, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1083
L_f114_b1081:
L_f114_b1082:
    leaq -80(%rbp), %r10
    leaq -936(%rbp), %r11
    leaq L_str_158(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f114_b1086
    jmp L_f114_b1085
L_f114_b1083:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1084:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1085:
    leaq L_str_159(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $47, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f114_b1088
L_f114_b1086:
L_f114_b1087:
    leaq L_str_160(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %rbx
    movl $23, %r8d
    movq %r8, %rcx
    movq %rcx, (%rbx)
    jmp L_f114_b1090
L_f114_b1088:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1089:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f114_b1090:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f114_b1091:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_explain_fix
.p2align 4
won_explain_fix:
    pushq %rbp
    movq %rsp, %rbp
    subq $912, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f115_b1092:
    leaq -32(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -56(%rbp), %r12
    leaq -32(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -80(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -80(%rbp), %r10
    leaq -104(%rbp), %r11
    leaq L_str_161(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1094
L_f115_b1093:
    leaq L_str_162(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $81, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1094:
    leaq -80(%rbp), %r10
    leaq -136(%rbp), %r11
    leaq L_str_163(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1099
L_f115_b1098:
    leaq L_str_164(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $71, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1099:
    leaq -80(%rbp), %r10
    leaq -168(%rbp), %r11
    leaq L_str_165(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1104
L_f115_b1103:
    leaq L_str_166(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $75, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1104:
    leaq -80(%rbp), %r10
    leaq -200(%rbp), %r11
    leaq L_str_167(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1109
L_f115_b1108:
    leaq L_str_168(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $88, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1109:
    leaq -80(%rbp), %r10
    leaq -232(%rbp), %r11
    leaq L_str_169(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1114
L_f115_b1113:
    leaq L_str_170(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $78, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1114:
    leaq -80(%rbp), %r10
    leaq -264(%rbp), %r11
    leaq L_str_171(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1119
L_f115_b1118:
    leaq L_str_172(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $67, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1119:
    leaq -80(%rbp), %r10
    leaq -296(%rbp), %r11
    leaq L_str_173(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1124
L_f115_b1123:
    leaq L_str_174(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $53, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1124:
    leaq -80(%rbp), %r10
    leaq -328(%rbp), %r11
    leaq L_str_175(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1129
L_f115_b1128:
    leaq L_str_176(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $79, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1129:
    leaq -80(%rbp), %r10
    leaq -360(%rbp), %r11
    leaq L_str_177(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1134
L_f115_b1133:
    leaq L_str_178(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $78, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1134:
    leaq -80(%rbp), %r10
    leaq -392(%rbp), %r11
    leaq L_str_179(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1139
L_f115_b1138:
    leaq L_str_180(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $69, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1139:
    leaq -80(%rbp), %r10
    leaq -424(%rbp), %r11
    leaq L_str_181(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1144
L_f115_b1143:
    leaq L_str_182(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $76, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1144:
L_f115_b1145:
    leaq -80(%rbp), %r10
    leaq -456(%rbp), %r11
    leaq L_str_183(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1149
L_f115_b1148:
    leaq L_str_184(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $65, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1151
L_f115_b1149:
L_f115_b1150:
    leaq -80(%rbp), %r10
    leaq -488(%rbp), %r11
    leaq L_str_185(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1154
    jmp L_f115_b1153
L_f115_b1151:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1152:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1153:
    leaq L_str_186(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $72, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1156
L_f115_b1154:
L_f115_b1155:
    leaq -80(%rbp), %r10
    leaq -520(%rbp), %r11
    leaq L_str_187(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1159
    jmp L_f115_b1158
L_f115_b1156:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1157:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1158:
    leaq L_str_188(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $76, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1161
L_f115_b1159:
L_f115_b1160:
    leaq -80(%rbp), %r10
    leaq -552(%rbp), %r11
    leaq L_str_189(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1164
    jmp L_f115_b1163
L_f115_b1161:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1162:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1163:
    leaq L_str_190(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $53, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1166
L_f115_b1164:
L_f115_b1165:
    leaq -80(%rbp), %r10
    leaq -584(%rbp), %r11
    leaq L_str_191(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1169
    jmp L_f115_b1168
L_f115_b1166:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1167:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1168:
    leaq L_str_192(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $57, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1171
L_f115_b1169:
L_f115_b1170:
    leaq -80(%rbp), %r10
    leaq -616(%rbp), %r11
    leaq L_str_193(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1174
    jmp L_f115_b1173
L_f115_b1171:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1172:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1173:
    leaq L_str_194(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $61, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1176
L_f115_b1174:
L_f115_b1175:
    leaq -80(%rbp), %r10
    leaq -648(%rbp), %r11
    leaq L_str_195(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1179
    jmp L_f115_b1178
L_f115_b1176:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1177:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1178:
    leaq L_str_196(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $69, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1181
L_f115_b1179:
L_f115_b1180:
    leaq -80(%rbp), %r10
    leaq -680(%rbp), %r11
    leaq L_str_197(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1184
    jmp L_f115_b1183
L_f115_b1181:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1182:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1183:
    leaq L_str_198(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $71, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1186
L_f115_b1184:
L_f115_b1185:
    leaq -80(%rbp), %r10
    leaq -712(%rbp), %r11
    leaq L_str_199(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1189
    jmp L_f115_b1188
L_f115_b1186:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1187:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1188:
    leaq L_str_200(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $49, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1191
L_f115_b1189:
L_f115_b1190:
    leaq -80(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_201(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1194
    jmp L_f115_b1193
L_f115_b1191:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1192:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1193:
    leaq L_str_202(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $67, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1196
L_f115_b1194:
L_f115_b1195:
    leaq -80(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_203(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1199
    jmp L_f115_b1198
L_f115_b1196:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1197:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1198:
    leaq L_str_204(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $80, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1201
L_f115_b1199:
L_f115_b1200:
    leaq -80(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_205(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1204
    jmp L_f115_b1203
L_f115_b1201:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1202:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1203:
    leaq L_str_206(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $60, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1206
L_f115_b1204:
L_f115_b1205:
    leaq -80(%rbp), %r10
    leaq -840(%rbp), %r11
    leaq L_str_207(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1209
    jmp L_f115_b1208
L_f115_b1206:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1207:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1208:
    leaq L_str_208(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $76, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1211
L_f115_b1209:
L_f115_b1210:
    leaq -80(%rbp), %r10
    leaq -872(%rbp), %r11
    leaq L_str_209(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f115_b1214
    jmp L_f115_b1213
L_f115_b1211:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1212:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1213:
    leaq L_str_210(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %r9
    movl $76, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    jmp L_f115_b1216
L_f115_b1214:
L_f115_b1215:
    leaq L_str_211(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%rbx)
    leaq 8(%rbx), %rbx
    movl $61, %r8d
    movq %r8, %rcx
    movq %rcx, (%rbx)
    jmp L_f115_b1218
L_f115_b1216:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1217:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f115_b1218:
    leaq -80(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f115_b1219:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_explain
.p2align 4
won_cmd_explain:
    pushq %rbp
    movq %rsp, %rbp
    subq $960, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
L_f116_b8268:
    movslq %ebx, %r9
    cmpq $3, %r9
    jl L_f116_b8269
L_f116_b8270:
    leaq -88(%rbp), %r12
    leaq -512(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -536(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movl $2, %r9d
    movslq %r8d, %r8
    cmpq %r8, %r9
    jl L_f116_b8276
L_f116_b8275:
    leaq -536(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f116_b8300
L_f116_b8279:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8285
L_f116_b8280:
    testq %r15, %r15
    ja L_f116_b8282
L_f116_b8283:
L_f116_b8284:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8285:
    leaq -536(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f116_b8300:
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -136(%rbp), %r12
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -152(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won_explain_title
    leaq -168(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -184(%rbp), %r12
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -200(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won_explain_fix
    leaq -216(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -232(%rbp), %r10
    leaq L_str_213(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f116_b8367
L_f116_b8301:
    leaq -256(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -280(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -280(%rbp), %rbx
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8304
L_f116_b8303:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8306
L_f116_b8304:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8306:
    leaq -280(%rbp), %rbx
    leaq -304(%rbp), %r8
    leaq L_str_214(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $72, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -648(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -648(%rbp), %r12
    leaq -648(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8310
L_f116_b8309:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8315
L_f116_b8310:
    testq %r13, %r13
    ja L_f116_b8312
L_f116_b8313:
L_f116_b8314:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8315:
    leaq -280(%rbp), %r10
    leaq -112(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -280(%rbp), %rbx
    leaq -320(%rbp), %r8
    leaq L_str_215(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $11, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -704(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -704(%rbp), %r12
    leaq -704(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8320
L_f116_b8319:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8325
L_f116_b8320:
    testq %r13, %r13
    ja L_f116_b8322
L_f116_b8323:
L_f116_b8324:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8325:
    leaq -280(%rbp), %rbx
    leaq -168(%rbp), %r8
    leaq -760(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -760(%rbp), %r12
    leaq -760(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8330
L_f116_b8329:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8335
L_f116_b8330:
    testq %r13, %r13
    ja L_f116_b8332
L_f116_b8333:
L_f116_b8334:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8335:
    leaq -280(%rbp), %rbx
    leaq -336(%rbp), %r8
    leaq L_str_216(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $9, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -816(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -816(%rbp), %r12
    leaq -816(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8340
L_f116_b8339:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8345
L_f116_b8340:
    testq %r13, %r13
    ja L_f116_b8342
L_f116_b8343:
L_f116_b8344:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8345:
    leaq -280(%rbp), %rbx
    leaq -216(%rbp), %r8
    leaq -872(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -872(%rbp), %r12
    leaq -872(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8350
L_f116_b8349:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8355
L_f116_b8350:
L_f116_b8351:
    testq %r13, %r13
    ja L_f116_b8352
L_f116_b8353:
L_f116_b8354:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8355:
L_f116_b8356:
    leaq -280(%rbp), %rbx
    leaq -352(%rbp), %r8
    leaq L_str_217(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
L_f116_b8357:
    leaq -928(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -928(%rbp), %r12
    leaq -928(%rbp), %r8
    movq 8(%r8), %r13
L_f116_b8358:
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8360
L_f116_b8359:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f116_b8365
L_f116_b8360:
L_f116_b8361:
    testq %r13, %r13
    ja L_f116_b8362
L_f116_b8363:
L_f116_b8364:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f116_b8365:
L_f116_b8366:
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -280(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f116_b8369
L_f116_b8367:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_218(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $2, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -168(%rbp), %r8
    movq (%r8), %r10
    movq 8(%r8), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_219(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $5, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -216(%rbp), %r8
    movq (%r8), %r10
    movq 8(%r8), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f116_b8368:
    jmp L_f116_b8371
L_f116_b8369:
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f116_b8370:
    jmp L_f116_b8368
L_f116_b8371:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f116_b8372
L_f116_b8269:
    leaq -64(%rbp), %r8
    leaq L_str_212(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $42, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f116_b8276:
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, %r14
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r15
    leaq -536(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f116_b8280
    jmp L_f116_b8279
L_f116_b8282:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f116_b8284
L_f116_b8312:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f116_b8314
L_f116_b8322:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f116_b8324
L_f116_b8332:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f116_b8334
L_f116_b8342:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f116_b8344
L_f116_b8352:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f116_b8354
L_f116_b8362:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f116_b8364
L_f116_b8372:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_json_extract_i64
.p2align 4
won_json_extract_i64:
    pushq %rbp
    movq %rsp, %rbp
    subq $528, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r8
L_f117_b8743:
    leaq -64(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -88(%rbp), %r12
    leaq -104(%rbp), %r8
    leaq L_str_220(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -240(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -264(%rbp), %r13
    movq -240(%rbp), %rax
    movq %rax, -528(%rbp)
    leaq -240(%rbp), %r8
    movq 8(%r8), %r15
    leaq -304(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -328(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -328(%rbp), %r14
    movq %r14, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f117_b8748
L_f117_b8747:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f117_b8753
L_f117_b8748:
    testq %r15, %r15
    ja L_f117_b8750
L_f117_b8751:
L_f117_b8752:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f117_b8753:
    leaq -328(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r12, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r12
    leaq -64(%rbp), %r8
    leaq -408(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -408(%rbp), %r13
    leaq -408(%rbp), %r8
    movq 8(%r8), %r14
    movq %r12, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f117_b8766
L_f117_b8765:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f117_b8771
L_f117_b8766:
    testq %r14, %r14
    ja L_f117_b8768
L_f117_b8769:
L_f117_b8770:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f117_b8771:
    leaq -128(%rbp), %r12
    leaq -152(%rbp), %r8
    leaq L_str_221(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $2, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -464(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -464(%rbp), %r13
    leaq -464(%rbp), %r8
    movq 8(%r8), %r14
    movq %r12, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f117_b8776
L_f117_b8775:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f117_b8781
L_f117_b8776:
    testq %r14, %r14
    ja L_f117_b8778
L_f117_b8779:
L_f117_b8780:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f117_b8781:
    movq 8(%rbx), %r8
    leaq -128(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f117_b8784
L_f117_b8783:
    leaq -128(%rbp), %r13
    movq 16(%r13), %r8
    testq %r8, %r8
    jbe L_f117_b8789
    jmp L_f117_b8788
L_f117_b8784:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f117_b8793
L_f117_b8789:
    jmp L_f117_b8790
.p2align 5
L_f117_b8793:
    leaq -128(%rbp), %r10
    movq 8(%r10), %r11
    movq %r9, %r10
    addq %r11, %r10
    movq 8(%rbx), %r11
    cmpq %r11, %r10
    ja L_f117_b8795
L_f117_b8794:
    movl $1, %r10d
    xorl %r11d, %r11d
    movq %r11, %rdi
    jmp L_f117_b8796
L_f117_b8795:
    leaq -128(%rbp), %r13
    movq 16(%r13), %r11
    testq %r11, %r11
    jbe L_f117_b8831
    jmp L_f117_b8830
.p2align 5
L_f117_b8796:
    leaq -128(%rbp), %r11
    movq 8(%r11), %rsi
    cmpq %rsi, %rdi
    setb %al
    movzbq %al, %r11
    testq %r11, %r11
    je L_f117_b8796_else
    jmp L_f117_b8797
L_f117_b8796_else:
    movq %r10, %rsi
    jmp L_f117_b8798
L_f117_b8797:
    movq (%rbx), %r11
    movq %r9, %rdx
    addq %rdi, %rdx
    movzbq (%r11,%rdx,1), %rdx
    movq -128(%rbp), %r14
    movzbq (%r14,%rdi,1), %r11
    movzbq %dl, %rdx
    movzbq %r11b, %r11
    cmpq %r11, %rdx
    je L_f117_b8800
    jmp L_f117_b8799
.p2align 5
L_f117_b8798:
    testq %rsi, %rsi
    je L_f117_b8803
    jmp L_f117_b8802
L_f117_b8799:
    xorl %esi, %esi
    jmp L_f117_b8798
L_f117_b8800:
    addq $1, %rdi
    jmp L_f117_b8796
L_f117_b8802:
    leaq -128(%rbp), %r10
    movq 8(%r10), %r11
    movq %r9, %r10
    addq %r11, %r10
    movq %r10, %r8
    jmp L_f117_b8805
L_f117_b8803:
    addq $1, %r9
    jmp L_f117_b8793
.p2align 5
L_f117_b8805:
    movq 8(%rbx), %rdi
    cmpq %rdi, %r8
    jae L_f117_b8807
L_f117_b8806:
    movq (%rbx), %rdi
    movzbq (%rdi,%r8,1), %rsi
    movzbq %sil, %r9
    cmpq $32, %r9
    sete %al
    movzbq %al, %rsi
    movl $1, %edi
    testq %rsi, %rsi
    je L_f117_b8808
    movq %rdi, %r10
    jmp L_f117_b8809
.p2align 5
L_f117_b8807:
    xorl %edi, %edi
    movq %r8, %r11
    movq %rdi, %r14
    jmp L_f117_b8813
L_f117_b8808:
    cmpq $9, %r9
    sete %al
    movzbq %al, %rsi
    movq %rsi, %r10
L_f117_b8809:
    testq %r10, %r10
    je L_f117_b8811
L_f117_b8810:
    addq $1, %r8
    jmp L_f117_b8805
L_f117_b8811:
    jmp L_f117_b8807
.p2align 5
L_f117_b8813:
    movq 8(%rbx), %r10
    cmpq %r10, %r11
    jae L_f117_b8815
L_f117_b8814:
    movq (%rbx), %r10
    movzbq (%r10,%r11,1), %rdi
    movzbq %dil, %r8
    cmpq $48, %r8
    setae %al
    movzbq %al, %rdi
    xorl %r10d, %r10d
    testq %rdi, %rdi
    je L_f117_b8814_else
    jmp L_f117_b8816
L_f117_b8814_else:
    movq %r10, %r9
    jmp L_f117_b8817
.p2align 5
L_f117_b8815:
    leaq -128(%rbp), %r15
    movq 16(%r15), %r10
    testq %r10, %r10
    jbe L_f117_b8824
    jmp L_f117_b8823
L_f117_b8816:
    cmpq $57, %r8
    setbe %al
    movzbq %al, %rdi
    movq %rdi, %r9
L_f117_b8817:
    testq %r9, %r9
    je L_f117_b8819
L_f117_b8818:
    imulq $10, %r14, %r14
    leaq -48(%r8), %rdi
    movzbq %dil, %rdi
    movzbq %dil, %rdi
    addq %rdi, %r14
    addq $1, %r11
    jmp L_f117_b8813
L_f117_b8819:
    jmp L_f117_b8815
L_f117_b8824:
L_f117_b8825:
L_f117_b8826:
    jmp L_f117_b8827
L_f117_b8831:
L_f117_b8832:
L_f117_b8833:
    jmp L_f117_b8834
L_f117_b8750:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -528(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r15, %r8
    movq %r8, 8(%r14)
    jmp L_f117_b8752
L_f117_b8768:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r14, %r8
    movq %r8, 8(%r12)
    jmp L_f117_b8770
L_f117_b8778:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r14, %r8
    movq %r8, 8(%r12)
    jmp L_f117_b8780
L_f117_b8788:
    movq (%r13), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%r13)
    leaq 8(%r13), %r10
    movq $0, (%r10)
    leaq 16(%r13), %r13
    movq $0, (%r13)
L_f117_b8790:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f117_b8823:
    movq (%r15), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%r15)
    leaq 8(%r15), %r9
    movq $0, (%r9)
    leaq 16(%r15), %r15
    movq $0, (%r15)
    jmp L_f117_b8825
L_f117_b8827:
    movq %r14, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f117_b8830:
    movq (%r13), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%r13)
    leaq 8(%r13), %r9
    movq $0, (%r9)
    leaq 16(%r13), %r13
    movq $0, (%r13)
    jmp L_f117_b8832
L_f117_b8834:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_json_extract_str
.p2align 4
won_json_extract_str:
    pushq %rbp
    movq %rsp, %rbp
    subq $576, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r12
    movq %rdx, %r8
L_f118_b9078:
    leaq -64(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -88(%rbp), %rax
    movq %rax, -576(%rbp)
    leaq -104(%rbp), %r8
    leaq L_str_222(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -296(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -320(%rbp), %r14
    movq -296(%rbp), %rax
    movq %rax, -568(%rbp)
    leaq -296(%rbp), %r8
    movq 8(%r8), %r15
    leaq -360(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -384(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -384(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f118_b9083
L_f118_b9082:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f118_b9088
L_f118_b9083:
    testq %r15, %r15
    ja L_f118_b9085
L_f118_b9086:
L_f118_b9087:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f118_b9088:
    leaq -384(%rbp), %r8
    movq %r14, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq -576(%rbp), %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r8
    movq %r8, %rdi
    movq -576(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r13
    leaq -64(%rbp), %r8
    leaq -464(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -464(%rbp), %r14
    leaq -464(%rbp), %r8
    movq 8(%r8), %r15
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f118_b9101
L_f118_b9100:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f118_b9106
L_f118_b9101:
    testq %r15, %r15
    ja L_f118_b9103
L_f118_b9104:
L_f118_b9105:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f118_b9106:
    leaq -128(%rbp), %r13
    leaq -152(%rbp), %r8
    leaq L_str_223(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $2, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -520(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -520(%rbp), %r14
    leaq -520(%rbp), %r8
    movq 8(%r8), %r15
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f118_b9111
L_f118_b9110:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f118_b9116
L_f118_b9111:
    testq %r15, %r15
    ja L_f118_b9113
L_f118_b9114:
L_f118_b9115:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f118_b9116:
    leaq -176(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -200(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 8(%r12), %r8
    leaq -128(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jb L_f118_b9118
L_f118_b9119:
    xorl %r8d, %r8d
    movq %r8, %r13
.p2align 5
L_f118_b9130:
    leaq -128(%rbp), %r8
    movq 8(%r8), %r9
    movq %r13, %r8
    addq %r9, %r8
    movq 8(%r12), %r9
    cmpq %r9, %r8
    ja L_f118_b9132
L_f118_b9131:
    movl $1, %r8d
    xorl %r9d, %r9d
    movq %r9, %r10
.p2align 5
L_f118_b9133:
    leaq -128(%rbp), %r9
    movq 8(%r9), %r11
    cmpq %r11, %r10
    setb %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f118_b9133_else
    jmp L_f118_b9134
L_f118_b9133_else:
    movq %r8, %r11
    jmp L_f118_b9135
L_f118_b9134:
    movq (%r12), %r9
    movq %r13, %rdi
    addq %r10, %rdi
    movzbq (%r9,%rdi,1), %rdi
    movq -128(%rbp), %rsi
    movzbq (%rsi,%r10,1), %r9
    movzbq %dil, %rdi
    movzbq %r9b, %r9
    cmpq %r9, %rdi
    je L_f118_b9137
    jmp L_f118_b9136
.p2align 5
L_f118_b9135:
    testq %r11, %r11
    je L_f118_b9140
    jmp L_f118_b9139
L_f118_b9136:
    xorl %r11d, %r11d
    jmp L_f118_b9135
L_f118_b9137:
    addq $1, %r10
    jmp L_f118_b9133
L_f118_b9139:
    leaq -128(%rbp), %r8
    movq 8(%r8), %r9
    movq %r13, %r8
    addq %r9, %r8
    movq %r8, %r14
    jmp L_f118_b9142
L_f118_b9140:
    addq $1, %r13
    jmp L_f118_b9130
.p2align 5
L_f118_b9142:
    movq 8(%r12), %r10
    cmpq %r10, %r14
    jae L_f118_b9144
L_f118_b9143:
    movq (%r12), %r10
    movzbq (%r10,%r14,1), %r11
    movzbq %r11b, %r8
    cmpq $32, %r8
    sete %al
    movzbq %al, %r11
    movl $1, %r10d
    testq %r11, %r11
    je L_f118_b9145
    movq %r10, %r9
    jmp L_f118_b9146
.p2align 5
L_f118_b9144:
    movq 8(%r12), %r10
    cmpq %r10, %r14
    jb L_f118_b9151
    jmp L_f118_b9150
L_f118_b9145:
    cmpq $9, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %r9
L_f118_b9146:
    testq %r9, %r9
    je L_f118_b9148
L_f118_b9147:
    addq $1, %r14
    jmp L_f118_b9142
L_f118_b9148:
    jmp L_f118_b9144
L_f118_b9150:
    leaq -200(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f118_b9154
L_f118_b9151:
L_f118_b9152:
    movq (%r12), %r8
    movzbq (%r8,%r14,1), %r9
    cmpq $34, %r9
    je L_f118_b9158
    jmp L_f118_b9157
L_f118_b9154:
L_f118_b9155:
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f118_b9156
L_f118_b9157:
    leaq 1(%r13), %r9
    movq %r9, %r13
    jmp L_f118_b9130
L_f118_b9158:
L_f118_b9159:
    leaq 1(%r14), %r9
    movq %r9, %r13
.p2align 5
L_f118_b9160:
    movq 8(%r12), %r8
    cmpq %r8, %r13
    jae L_f118_b9162
L_f118_b9161:
    movq (%r12), %r8
    movzbq (%r8,%r13,1), %r10
    movzbq %r10b, %r8
    cmpq $34, %r8
    jne L_f118_b9164
    jmp L_f118_b9163
.p2align 5
L_f118_b9162:
    leaq -200(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f118_b9167
L_f118_b9163:
    jmp L_f118_b9162
L_f118_b9164:
L_f118_b9165:
    leaq -200(%rbp), %r11
    movq %r11, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    addq $1, %r13
    jmp L_f118_b9160
L_f118_b9167:
L_f118_b9168:
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f118_b9169
L_f118_b9085:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -568(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f118_b9087
L_f118_b9103:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f118_b9105
L_f118_b9113:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f118_b9115
L_f118_b9118:
    leaq -200(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f118_b9132:
    leaq -200(%rbp), %r9
    movq %rbx, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r11
    movq %r11, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f118_b9156:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f118_b9169:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_wrap_line_in_unsafe
.p2align 4
won_wrap_line_in_unsafe:
    pushq %rbp
    movq %rsp, %rbp
    subq $864, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -704(%rbp)
    movq %rsi, -848(%rbp)
    movq %rdx, -712(%rbp)
L_f119_b9257:
    leaq -80(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -104(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    xorl %r9d, %r9d
    xorl %r10d, %r10d
    movq %r8, %r14
    movq %r9, %r15
    movq %r10, -728(%rbp)
.p2align 5
L_f119_b9258:
    movq -848(%rbp), %rax
    movq 8(%rax), %r8
    movq -728(%rbp), %rax
    cmpq %r8, %rax
    ja L_f119_b9260
L_f119_b9259:
    movl $10, %r8d
    movq -848(%rbp), %rax
    movq 8(%rax), %r9
    movq -728(%rbp), %rax
    cmpq %r9, %rax
    jae L_f119_b9262
L_f119_b9261:
    movq -848(%rbp), %rax
    movq (%rax), %r9
    addq -728(%rbp), %r9
    movzbq (%r9), %r10
    movq %r10, %r9
    jmp L_f119_b9263
L_f119_b9262:
    movq %r8, %r9
L_f119_b9263:
    movzbq %r9b, %r9
    cmpq $10, %r9
    sete %al
    movzbq %al, %r10
    movl $1, %r8d
    testq %r10, %r10
    je L_f119_b9264
    movq %r8, %r9
    jmp L_f119_b9265
L_f119_b9264:
    movq -848(%rbp), %rax
    movq 8(%rax), %r8
    movq -728(%rbp), %rax
    cmpq %r8, %rax
    sete %al
    movzbq %al, %r10
    movq %r10, %r9
L_f119_b9265:
    testq %r9, %r9
    je L_f119_b9267
L_f119_b9266:
    movq -728(%rbp), %rax
    subq %r15, %rax
    movq %rax, -840(%rbp)
    cmpq -712(%rbp), %r14
    sete %al
    movzbq %al, %r8
    xorl %r9d, %r9d
    testq %r8, %r8
    je L_f119_b9266_else
    jmp L_f119_b9269
L_f119_b9266_else:
    movq %r9, -720(%rbp)
    jmp L_f119_b9270
L_f119_b9267:
.p2align 5
L_f119_b9268:
    movq -728(%rbp), %rax
    addq $1, %rax
    movq %rax, %r9
    movq %r9, -728(%rbp)
    jmp L_f119_b9258
L_f119_b9269:
    movq -840(%rbp), %rax
    testq %rax, %rax
    seta %al
    movzbq %al, %r9
    movq %r9, -720(%rbp)
L_f119_b9270:
    movq -720(%rbp), %rax
    testq %rax, %rax
    je L_f119_b9272
L_f119_b9271:
    xorl %r8d, %r8d
    movq %r8, %rbx
    jmp L_f119_b9274
L_f119_b9272:
    movq -840(%rbp), %rax
    testq %rax, %rax
    jbe L_f119_b9346
    jmp L_f119_b9345
.p2align 5
L_f119_b9273:
    addq $1, %r14
    movq -728(%rbp), %rax
    addq $1, %rax
    movq %rax, %r15
    jmp L_f119_b9268
.p2align 5
L_f119_b9274:
    cmpq -840(%rbp), %rbx
    jae L_f119_b9276
L_f119_b9275:
    movq -848(%rbp), %rax
    movq (%rax), %r10
    movq %r15, %r11
    addq %rbx, %r11
    movzbq (%r10,%r11,1), %r11
    cmpq $32, %r11
    jne L_f119_b9308
    jmp L_f119_b9307
.p2align 5
L_f119_b9276:
    leaq -192(%rbp), %rax
    movq %rax, -736(%rbp)
    movq -848(%rbp), %rax
    movq (%rax), %r10
    movq %r15, %r11
    addq %rbx, %r11
    movq %r10, %rax
    addq %r11, %rax
    movq %rax, -744(%rbp)
    movq -840(%rbp), %rax
    subq %rbx, %rax
    movq %rax, -752(%rbp)
    leaq -552(%rbp), %r10
    movq $0, (%r10)
    leaq 8(%r10), %rdi
    movq $0, (%rdi)
    leaq 16(%r10), %rdi
    movq $0, (%rdi)
    leaq -576(%rbp), %r11
    movq %r11, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -576(%rbp), %rax
    movq %rax, -760(%rbp)
    movq -760(%rbp), %rdi
    movq -752(%rbp), %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r11
    testq %r11, %r11
    je L_f119_b9280
L_f119_b9279:
    xorl %r10d, %r10d
    movq %r10, %r11
    jmp L_f119_b9285
L_f119_b9280:
    movq -752(%rbp), %rax
    testq %rax, %rax
    ja L_f119_b9282
L_f119_b9283:
L_f119_b9284:
    movq -760(%rbp), %rax
    movq (%rax), %r10
    movq -760(%rbp), %rax
    movq 8(%rax), %rdi
    movb $0, (%r10,%rdi,1)
    movl $1, %r10d
    movq %r10, %r11
L_f119_b9285:
    leaq -576(%rbp), %r10
    movq -736(%rbp), %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    movq -736(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -216(%rbp), %r10
    leaq -240(%rbp), %r11
    leaq L_str_224(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $4, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    leaq -656(%rbp), %rax
    movq %rax, -768(%rbp)
    movq -768(%rbp), %rdi
    movq %r11, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -656(%rbp), %r11
    movq 8(%r11), %rax
    movq %rax, -776(%rbp)
    movq 8(%r10), %r11
    movq -776(%rbp), %rax
    cmpq %r11, %rax
    jbe L_f119_b9296
L_f119_b9295:
    xorl %r11d, %r11d
    movq %r11, -808(%rbp)
    jmp L_f119_b9306
L_f119_b9296:
    movq (%r10), %r11
    movq -656(%rbp), %rax
    movq %rax, -784(%rbp)
    movq -776(%rbp), %rax
    movq -776(%rbp), %rcx
    cmpq %rcx, %rax
    je L_f119_b9300
L_f119_b9299:
    xorl %r10d, %r10d
    movq %r10, %rdi
    jmp L_f119_b9305
L_f119_b9300:
    movq -776(%rbp), %rax
    testq %rax, %rax
    jne L_f119_b9303
L_f119_b9302:
    movl $1, %r10d
    movq %r10, %rdi
L_f119_b9305:
    movq %rdi, -808(%rbp)
L_f119_b9306:
    movq $-1, %r9
    movq -808(%rbp), %rax
    testq %rax, %rax
    je L_f119_b9311
    jmp L_f119_b9310
L_f119_b9307:
    addq $1, %rbx
    jmp L_f119_b9274
L_f119_b9308:
    jmp L_f119_b9276
L_f119_b9310:
    movl $4, %r10d
    leaq -216(%rbp), %r11
    movq 8(%r11), %rax
    movq %rax, -816(%rbp)
    movq -216(%rbp), %rsi
    movq %r10, %r11
    jmp L_f119_b9313
L_f119_b9311:
    movq %r9, %r10
.p2align 5
L_f119_b9312:
    movq $0, -792(%rbp)
    movq -808(%rbp), %rax
    testq %rax, %rax
    je L_f119_b9312_else
    jmp L_f119_b9319
L_f119_b9312_else:
    movq -792(%rbp), %rax
    movq %rax, -800(%rbp)
    jmp L_f119_b9320
.p2align 5
L_f119_b9313:
    cmpq -816(%rbp), %r11
    setb %al
    movzbq %al, %rdx
    testq %rdx, %rdx
    je L_f119_b9313_else
    jmp L_f119_b9314
L_f119_b9313_else:
    movq %r9, %r10
    jmp L_f119_b9315
L_f119_b9314:
    movzbq (%rsi,%r11,1), %r8
    cmpq $61, %r8
    jne L_f119_b9317
    jmp L_f119_b9316
.p2align 5
L_f119_b9315:
    jmp L_f119_b9312
L_f119_b9316:
    movq %r11, %r10
    jmp L_f119_b9315
L_f119_b9317:
    addq $1, %r11
    jmp L_f119_b9313
L_f119_b9319:
    cmpq $4, %r10
    setg %al
    movzbq %al, %r9
    movq %r9, -800(%rbp)
L_f119_b9320:
    movq -800(%rbp), %rax
    testq %rax, %rax
    jne L_f119_b9321
L_f119_b9322:
    xorl %r8d, %r8d
    movq %r8, -856(%rbp)
    jmp L_f119_b9337
.p2align 5
L_f119_b9323:
    movq -848(%rbp), %rax
    movq 8(%rax), %r8
    movq -728(%rbp), %rax
    cmpq %r8, %rax
    jae L_f119_b9341
    jmp L_f119_b9340
.p2align 5
L_f119_b9324:
    cmpq %rbx, %r13
    jae L_f119_b9326
L_f119_b9325:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    addq $1, %r13
    jmp L_f119_b9324
L_f119_b9326:
    leaq -104(%rbp), %r10
    leaq -408(%rbp), %r11
    leaq L_str_225(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -376(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -424(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -440(%rbp), %r11
    leaq L_str_226(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    xorl %r8d, %r8d
    movq %r8, %r12
.p2align 5
L_f119_b9327:
    cmpq %rbx, %r12
    jae L_f119_b9329
L_f119_b9328:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    addq $1, %r12
    jmp L_f119_b9327
L_f119_b9329:
    leaq -104(%rbp), %r10
    leaq -464(%rbp), %r11
    leaq L_str_227(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    xorl %r8d, %r8d
    movq %r8, %r12
.p2align 5
L_f119_b9330:
    leaq 4(%rbx), %r9
    cmpq %r9, %r12
    jae L_f119_b9332
L_f119_b9331:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    addq $1, %r12
    jmp L_f119_b9330
L_f119_b9332:
    leaq -104(%rbp), %r10
    movq -216(%rbp), %r9
    leaq 4(%r9), %r11
    leaq -216(%rbp), %r8
    movq 8(%r8), %r9
    leaq -4(%r9), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    leaq -376(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -320(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f119_b9323
.p2align 5
L_f119_b9337:
    movq -856(%rbp), %rax
    cmpq %rbx, %rax
    jae L_f119_b9339
L_f119_b9338:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    movq -856(%rbp), %rax
    addq $1, %rax
    movq %rax, %r9
    movq %r9, -856(%rbp)
    jmp L_f119_b9337
L_f119_b9339:
    leaq -104(%rbp), %r10
    leaq -496(%rbp), %r11
    leaq L_str_228(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -512(%rbp), %r11
    leaq L_str_229(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq -848(%rbp), %rax
    movq (%rax), %r8
    movq %r8, %r11
    addq %r15, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    movq -840(%rbp), %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    jmp L_f119_b9323
L_f119_b9341:
L_f119_b9342:
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f119_b9273
L_f119_b9346:
L_f119_b9347:
    movq -848(%rbp), %rax
    movq 8(%rax), %r8
    movq -728(%rbp), %rax
    cmpq %r8, %rax
    jb L_f119_b9348
L_f119_b9349:
L_f119_b9350:
    jmp L_f119_b9273
L_f119_b9260:
    leaq -104(%rbp), %r9
    movq -704(%rbp), %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f119_b9282:
    movq -760(%rbp), %rax
    movq (%rax), %r10
    movq -760(%rbp), %rax
    movq 8(%rax), %rdi
    addq %rdi, %r10
    movq %r10, %rdi
    movq -744(%rbp), %rsi
    movq -752(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %rdi
    movq -760(%rbp), %rax
    movq 8(%rax), %r10
    addq -752(%rbp), %r10
    movq -760(%rbp), %rax
    movq %r10, 8(%rax)
    jmp L_f119_b9284
L_f119_b9303:
    movq %r11, %rdi
    movq -784(%rbp), %rsi
    movq -776(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
    jmp L_f119_b9305
L_f119_b9321:
    leaq -296(%rbp), %rax
    movq %rax, -824(%rbp)
    movq -216(%rbp), %r9
    leaq 4(%r9), %r11
    leaq -4(%r10), %r9
    movq %r9, %r10
    movq -824(%rbp), %rdi
    movq %r11, %rsi
    movq %r10, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -320(%rbp), %r8
    movq %r8, %rdi
    movq -824(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -352(%rbp), %rax
    movq %rax, -832(%rbp)
    leaq -320(%rbp), %r10
    movq -832(%rbp), %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -376(%rbp), %r8
    movq %r8, %rdi
    movq -832(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %r8d, %r8d
    movq %r8, %r13
    jmp L_f119_b9324
L_f119_b9340:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $10, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    jmp L_f119_b9342
L_f119_b9345:
    leaq -104(%rbp), %r10
    movq -848(%rbp), %rax
    movq (%rax), %r8
    movq %r8, %r11
    addq %r15, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    movq -840(%rbp), %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    jmp L_f119_b9347
L_f119_b9348:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $10, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    jmp L_f119_b9350

.globl won_cmd_fix
.p2align 4
won_cmd_fix:
    pushq %rbp
    movq %rsp, %rbp
    subq $1520, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
L_f120_b9353:
    leaq -64(%rbp), %r10
    leaq L_str_230(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, -1384(%rbp)
    leaq -88(%rbp), %r10
    leaq L_str_231(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, -1392(%rbp)
    leaq -120(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -144(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1408(%rbp)
    movl $2, %r8d
    movq %rbx, %rax
    movslq %eax, %rax
    movq %rax, -1400(%rbp)
    movq %r8, %r15
.p2align 5
L_f120_b9354:
    movslq %r15d, %r13
    cmpq -1400(%rbp), %r13
    setl %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f120_b9354_else
    jmp L_f120_b9355
L_f120_b9354_else:
    movq -1408(%rbp), %rax
    movq %rax, -1416(%rbp)
    jmp L_f120_b9385
L_f120_b9355:
    leaq -184(%rbp), %rbx
    leaq -1280(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1304(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r13, %r13
    setl %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f120_b9357
    movq %r8, %r10
L_f120_b9358:
    testq %r10, %r10
    je L_f120_b9360
L_f120_b9359:
    leaq -1304(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f120_b9384
L_f120_b9363:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f120_b9369
L_f120_b9364:
    testq %r12, %r12
    ja L_f120_b9366
L_f120_b9367:
L_f120_b9368:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f120_b9369:
    leaq -1304(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f120_b9384:
    leaq -208(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -208(%rbp), %r10
    leaq -232(%rbp), %r11
    leaq L_str_232(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f120_b9387
    jmp L_f120_b9386
.p2align 5
L_f120_b9385:
    leaq -144(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jne L_f120_b9396
    jmp L_f120_b9395
L_f120_b9386:
    leaq -208(%rbp), %rbx
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -144(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1416(%rbp)
    jmp L_f120_b9385
L_f120_b9387:
    addq $1, %r13
    movslq %r13d, %r15
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f120_b9354
L_f120_b9395:
    leaq -248(%rbp), %r8
    leaq L_str_233(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $32, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -1416(%rbp), %rax
    testq %rax, %rax
    je L_f120_b9399
    jmp L_f120_b9398
L_f120_b9396:
    leaq -272(%rbp), %r12
    movq %r12, %rdi
    call won_resolve_wonc
    leaq -296(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -328(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -352(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -352(%rbp), %r10
    leaq -376(%rbp), %r11
    leaq L_str_234(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -352(%rbp), %r10
    leaq -392(%rbp), %r11
    leaq L_str_235(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -352(%rbp), %r10
    leaq -144(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -424(%rbp), %r12
    leaq -296(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -440(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -352(%rbp), %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -472(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -472(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    jne L_f120_b9401
L_f120_b9400:
    movq -1392(%rbp), %rax
    testq %rax, %rax
    je L_f120_b9404
L_f120_b9403:
    leaq -488(%rbp), %r8
    leaq L_str_236(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r11
    movl $104, %r9d
    movq %r9, %rcx
    movq %rcx, (%r11)
    movq (%r8), %r11
    movq %r11, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f120_b9405
L_f120_b9404:
    leaq -504(%rbp), %r8
    leaq L_str_237(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r11
    movl $33, %r9d
    movq %r9, %rcx
    movq %rcx, (%r11)
    movq (%r8), %r11
    movq %r11, %rdi
    xorl %eax, %eax
    call puts
L_f120_b9405:
    leaq -352(%rbp), %r11
    movq %r11, %rdi
    call won_String__drop
    leaq -296(%rbp), %r11
    movq %r11, %rdi
    call won_String__drop
L_f120_b9409:
    movq -1416(%rbp), %rax
    testq %rax, %rax
    je L_f120_b9411
    jmp L_f120_b9410
L_f120_b9412:
    testq %rbx, %rbx
    setg %al
    movzbq %al, %r9
    movq %r9, %r10
L_f120_b9413:
    testq %r10, %r10
    jne L_f120_b9414
L_f120_b9415:
    movq -1448(%rbp), %r14
    movq %r13, %r15
    movq -1432(%rbp), %r12
.p2align 5
L_f120_b9416:
    movq -1392(%rbp), %rax
    testq %rax, %rax
    je L_f120_b9430
    jmp L_f120_b9429
L_f120_b9417:
    leaq -680(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9418:
    leaq -680(%rbp), %r8
    movq %r8, %rdi
    movq -1440(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1456(%rbp)
    movq -1384(%rbp), %rax
    testq %rax, %rax
    jne L_f120_b9419
L_f120_b9420:
    movq -1448(%rbp), %r14
    movq %r13, %r15
.p2align 5
L_f120_b9421:
    movq -1456(%rbp), %r12
    jmp L_f120_b9416
L_f120_b9423:
    movq -1448(%rbp), %rax
    movq %rax, -1496(%rbp)
    movq %r13, -1504(%rbp)
L_f120_b9424:
L_f120_b9425:
    leaq -864(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9426:
L_f120_b9427:
    leaq -808(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9428:
    movq -1496(%rbp), %r14
    movq -1504(%rbp), %r15
    jmp L_f120_b9421
L_f120_b9429:
    leaq -1008(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1032(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    leaq -1056(%rbp), %r11
    leaq L_str_243(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $68, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    leaq -568(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1032(%rbp), %r10
    leaq -1072(%rbp), %r11
    leaq L_str_244(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    leaq -1088(%rbp), %r11
    leaq L_str_245(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    leaq -680(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1032(%rbp), %r10
    leaq -1104(%rbp), %r11
    leaq L_str_246(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    leaq -1120(%rbp), %r11
    leaq L_str_247(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1032(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f120_b9432
L_f120_b9430:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r13
    leaq L_str_248(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $14, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -568(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %rax
    movq %rax, -1512(%rbp)
    movq %r13, %rdi
    movq %r11, %rsi
    movq -1512(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_249(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $6, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r13, %rdi
    movq %rbx, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_i64
    leaq L_str_250(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $8, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -680(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %rbx
    movq %r13, %rdi
    movq %r11, %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_251(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $9, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r14, %r10
    andq $1, %r10
    movq %r13, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    leaq L_str_252(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $10, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r15, %r10
    andq $1, %r10
    movq %r13, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %rbx
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %rbx, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f120_b9431:
    xorl %r9d, %r9d
    movq -1384(%rbp), %rax
    testq %rax, %rax
    je L_f120_b9431_else
    jmp L_f120_b9434
L_f120_b9431_else:
    movq %r9, %r8
    jmp L_f120_b9435
L_f120_b9432:
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9433:
    jmp L_f120_b9431
L_f120_b9434:
    testq %r15, %r15
    sete %al
    movzbq %al, %r9
    movq %r9, %r8
L_f120_b9435:
    testq %r8, %r8
    je L_f120_b9437
L_f120_b9436:
    testq %r12, %r12
    je L_f120_b9440
    jmp L_f120_b9439
L_f120_b9437:
L_f120_b9438:
    testq %r12, %r12
    je L_f120_b9450
    jmp L_f120_b9449
L_f120_b9440:
L_f120_b9441:
    leaq -568(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9442:
L_f120_b9443:
    leaq -352(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9444:
L_f120_b9445:
    leaq -296(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9446:
    movq -1416(%rbp), %rax
    testq %rax, %rax
    je L_f120_b9448
    jmp L_f120_b9447
L_f120_b9450:
L_f120_b9451:
    leaq -568(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9452:
L_f120_b9453:
    leaq -352(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9454:
L_f120_b9455:
    leaq -296(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9456:
    movq -1416(%rbp), %rax
    testq %rax, %rax
    je L_f120_b9458
    jmp L_f120_b9457
L_f120_b9357:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movslq %r8d, %r8
    cmpq %r8, %r13
    setge %al
    movzbq %al, %r9
    movq %r9, %r10
    jmp L_f120_b9358
L_f120_b9360:
    movq %r15, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -1424(%rbp)
    movq %r15, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r12
    leaq -1304(%rbp), %r14
    movq %r14, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f120_b9364
    jmp L_f120_b9363
L_f120_b9366:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1424(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r12, %r8
    movq %r8, 8(%r14)
    jmp L_f120_b9368
L_f120_b9398:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9399:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f120_b9401:
    leaq -528(%rbp), %rbx
    leaq -472(%rbp), %r10
    leaq -544(%rbp), %r11
    leaq L_str_238(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -568(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -472(%rbp), %r10
    leaq -592(%rbp), %r11
    leaq L_str_239(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, %rbx
    movq $0, -1448(%rbp)
    xorl %r13d, %r13d
    leaq -640(%rbp), %r14
    leaq -656(%rbp), %r10
    leaq L_str_240(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $22, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r14, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -680(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1432(%rbp)
    leaq -568(%rbp), %r10
    leaq -704(%rbp), %r11
    leaq L_str_241(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    xorl %r9d, %r9d
    testq %r8, %r8
    je L_f120_b9401_else
    jmp L_f120_b9412
L_f120_b9401_else:
    movq %r9, %r10
    jmp L_f120_b9413
L_f120_b9410:
    leaq -144(%rbp), %r11
    movq %r11, %rdi
    call won_String__drop
L_f120_b9411:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f120_b9414:
    leaq -728(%rbp), %rax
    movq %rax, -1440(%rbp)
    leaq -744(%rbp), %r10
    leaq L_str_242(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $23, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1440(%rbp), %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    jmp L_f120_b9417
L_f120_b9419:
    leaq -768(%rbp), %rax
    movq %rax, -1464(%rbp)
    leaq -144(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -784(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq -1464(%rbp), %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -808(%rbp), %r8
    movq %r8, %rdi
    movq -1464(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -840(%rbp), %rax
    movq %rax, -1472(%rbp)
    leaq -808(%rbp), %r10
    movq -1472(%rbp), %rdi
    movq %r10, %rsi
    movq %rbx, %rdx
    call won_wrap_line_in_unsafe
    leaq -864(%rbp), %r8
    movq %r8, %rdi
    movq -1472(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -144(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -888(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -864(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -904(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    testq %r8, %r8
    je L_f120_b9423
L_f120_b9422:
    movq $1, -1480(%rbp)
    leaq -936(%rbp), %rax
    movq %rax, -1488(%rbp)
    leaq -296(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -952(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -352(%rbp), %r11
    movq -1488(%rbp), %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -984(%rbp), %r8
    movq %r8, %rdi
    movq -1488(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -984(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    movq -1480(%rbp), %rax
    movq %rax, -1496(%rbp)
    movq %r10, -1504(%rbp)
    jmp L_f120_b9424
L_f120_b9439:
    leaq -680(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f120_b9440
L_f120_b9447:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9448:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f120_b9449:
    leaq -680(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f120_b9450
L_f120_b9457:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f120_b9458:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_agent_rules
.p2align 4
won_cmd_agent_rules:
    pushq %rbp
    movq %rsp, %rbp
    subq $1024, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
L_f121_b9600:
    leaq -64(%rbp), %r10
    leaq L_str_253(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, -976(%rbp)
    leaq -96(%rbp), %r13
    leaq -112(%rbp), %r8
    leaq L_str_254(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -632(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -656(%rbp), %r14
    movq -632(%rbp), %rax
    movq %rax, -984(%rbp)
    leaq -632(%rbp), %r8
    movq 8(%r8), %r12
    leaq -696(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -720(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -720(%rbp), %r15
    movq %r15, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f121_b9605
L_f121_b9604:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f121_b9610
L_f121_b9605:
    testq %r12, %r12
    ja L_f121_b9607
L_f121_b9608:
L_f121_b9609:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f121_b9610:
    leaq -720(%rbp), %r8
    movq %r14, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r13, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -136(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1000(%rbp)
    movl $2, %r8d
    movq %rbx, %rax
    movslq %eax, %rax
    movq %rax, -992(%rbp)
    movq %r8, %r13
.p2align 5
L_f121_b9620:
    movslq %r13d, %r15
    cmpq -992(%rbp), %r15
    setl %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f121_b9620_else
    jmp L_f121_b9621
L_f121_b9620_else:
    movq -1000(%rbp), %rax
    movq %rax, -1008(%rbp)
    jmp L_f121_b9664
L_f121_b9621:
    leaq -176(%rbp), %rbx
    leaq -808(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -832(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r15, %r15
    setl %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f121_b9623
    movq %r8, %r10
L_f121_b9624:
    testq %r10, %r10
    je L_f121_b9626
L_f121_b9625:
    leaq -832(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f121_b9650
L_f121_b9629:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f121_b9635
L_f121_b9630:
    testq %r14, %r14
    ja L_f121_b9632
L_f121_b9633:
L_f121_b9634:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f121_b9635:
    leaq -832(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f121_b9650:
    leaq -200(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -200(%rbp), %r8
    leaq -224(%rbp), %r9
    leaq L_str_255(%rip), %r10
    movq %r10, %rcx
    movq %rcx, (%r9)
    leaq 8(%r9), %r11
    movl $2, %r10d
    movq %r10, %rcx
    movq %rcx, (%r11)
    leaq -928(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -928(%rbp), %r9
    movq 8(%r9), %r10
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jbe L_f121_b9653
L_f121_b9652:
    xorl %r9d, %r9d
    movq %r9, %r11
    jmp L_f121_b9663
L_f121_b9653:
    movq (%r8), %rbx
    movq -928(%rbp), %r12
    cmpq %r10, %r10
    je L_f121_b9657
L_f121_b9656:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f121_b9662
L_f121_b9657:
    testq %r10, %r10
    jne L_f121_b9660
L_f121_b9659:
    movl $1, %r8d
    movq %r8, %r9
L_f121_b9662:
    movq %r9, %r11
L_f121_b9663:
    testq %r11, %r11
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f121_b9666
    jmp L_f121_b9665
.p2align 5
L_f121_b9664:
    leaq -248(%rbp), %rbx
    leaq -136(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -264(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -288(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -288(%rbp), %r10
    leaq -312(%rbp), %r11
    leaq L_str_256(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -336(%rbp), %rbx
    movq %rbx, %rdi
    call won_default_agents_md
    leaq -360(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq -976(%rbp), %rax
    testq %rax, %rax
    je L_f121_b9675
    jmp L_f121_b9674
L_f121_b9665:
    leaq -200(%rbp), %rbx
    leaq -136(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -136(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1008(%rbp)
    jmp L_f121_b9664
L_f121_b9666:
    addq $1, %r15
    movslq %r15d, %r13
    leaq -200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f121_b9620
L_f121_b9674:
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -384(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    je L_f121_b9678
    jmp L_f121_b9677
L_f121_b9675:
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -464(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -360(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -480(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_261(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $23, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
    leaq -360(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f121_b9693
L_f121_b9678:
L_f121_b9679:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r13
    leaq L_str_259(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $26, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r14
    movq %r13, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_260(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r14
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r14, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f121_b9686
L_f121_b9680:
    leaq -360(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9681:
L_f121_b9682:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9683:
    movq -1008(%rbp), %rax
    testq %rax, %rax
    je L_f121_b9685
    jmp L_f121_b9684
L_f121_b9686:
    leaq -360(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9687:
L_f121_b9688:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9689:
    movq -1008(%rbp), %rax
    testq %rax, %rax
    je L_f121_b9691
    jmp L_f121_b9690
L_f121_b9693:
L_f121_b9694:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9695:
    movq -1008(%rbp), %rax
    testq %rax, %rax
    je L_f121_b9697
    jmp L_f121_b9696
L_f121_b9607:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -984(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r12, %r8
    movq %r8, 8(%r15)
    jmp L_f121_b9609
L_f121_b9623:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movslq %r8d, %r8
    cmpq %r8, %r15
    setge %al
    movzbq %al, %r9
    movq %r9, %r10
    jmp L_f121_b9624
L_f121_b9626:
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -1016(%rbp)
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r14
    leaq -832(%rbp), %r12
    movq %r12, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f121_b9630
    jmp L_f121_b9629
L_f121_b9632:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1016(%rbp), %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r14, %r8
    movq %r8, 8(%r12)
    jmp L_f121_b9634
L_f121_b9660:
    movq %rbx, %rdi
    movq %r12, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r9
    jmp L_f121_b9662
L_f121_b9677:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_257(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $21, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_258(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f121_b9680
L_f121_b9684:
    leaq -136(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9685:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f121_b9690:
    leaq -136(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9691:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f121_b9696:
    leaq -136(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f121_b9697:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_context
.p2align 4
won_cmd_context:
    pushq %rbp
    movq %rsp, %rbp
    subq $944, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -944(%rbp)
L_f122_b9875:
    leaq -72(%rbp), %r12
    leaq -88(%rbp), %r8
    leaq L_str_262(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $12, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -504(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -528(%rbp), %r13
    movq -504(%rbp), %r14
    leaq -504(%rbp), %r8
    movq 8(%r8), %r15
    leaq -568(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -592(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -592(%rbp), %rbx
    movq %rbx, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f122_b9880
L_f122_b9879:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f122_b9885
L_f122_b9880:
    testq %r15, %r15
    jbe L_f122_b9883
L_f122_b9882:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r15, %r8
    movq %r8, 8(%rbx)
    jmp L_f122_b9884
L_f122_b9883:
L_f122_b9884:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f122_b9885:
    leaq -592(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r12, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %ebx
    movq -944(%rbp), %rax
    movslq %eax, %rax
    movq %rax, %r9
    cmpq $3, %r9
    jl L_f122_b9925
L_f122_b9895:
    leaq -144(%rbp), %r12
    leaq -680(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -704(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movl $2, %r9d
    movslq %r8d, %r8
    cmpq %r8, %r9
    jl L_f122_b9900
L_f122_b9899:
    leaq -704(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f122_b9924
L_f122_b9900:
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, %r14
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r15
    leaq -704(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f122_b9904
L_f122_b9903:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f122_b9909
L_f122_b9904:
    testq %r15, %r15
    jbe L_f122_b9907
L_f122_b9906:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f122_b9908
L_f122_b9907:
L_f122_b9908:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f122_b9909:
    leaq -704(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f122_b9924:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, %r12
    jmp L_f122_b9926
L_f122_b9925:
    movq %rbx, %r12
L_f122_b9926:
    leaq -168(%rbp), %rbx
    movq %rbx, %rdi
    call won_resolve_wonc
    leaq -192(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -224(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -248(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -248(%rbp), %rbx
    leaq -272(%rbp), %r8
    leaq L_str_263(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -800(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 8(%rbx), %r8
    testq %r8, %r8
    jbe L_f122_b9934
L_f122_b9928:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f122_b9931
L_f122_b9930:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f122_b9933
L_f122_b9931:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f122_b9933:
    jmp L_f122_b9935
L_f122_b9934:
L_f122_b9935:
    leaq -800(%rbp), %r8
    leaq -840(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -840(%rbp), %r13
    leaq -840(%rbp), %r8
    movq 8(%r8), %r14
    movq %rbx, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f122_b9939
L_f122_b9938:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f122_b9944
L_f122_b9939:
    testq %r14, %r14
    jbe L_f122_b9942
L_f122_b9941:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r14, %r8
    movq %r8, 8(%rbx)
    jmp L_f122_b9943
L_f122_b9942:
L_f122_b9943:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f122_b9944:
    leaq -248(%rbp), %rbx
    leaq -112(%rbp), %r13
    movq 8(%rbx), %r8
    testq %r8, %r8
    jbe L_f122_b9954
L_f122_b9948:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f122_b9951
L_f122_b9950:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f122_b9953
L_f122_b9951:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f122_b9953:
    jmp L_f122_b9955
L_f122_b9954:
L_f122_b9955:
    movq (%r13), %r14
    movq 8(%r13), %r15
    movq %rbx, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f122_b9958
L_f122_b9957:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f122_b9963
L_f122_b9958:
L_f122_b9959:
    testq %r15, %r15
    jbe L_f122_b9961
L_f122_b9960:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r15, %r8
    movq %r8, 8(%rbx)
    jmp L_f122_b9962
L_f122_b9961:
L_f122_b9962:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f122_b9963:
L_f122_b9964:
    leaq -304(%rbp), %rbx
    leaq -192(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -320(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -248(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -352(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -376(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -400(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -400(%rbp), %r10
    leaq -424(%rbp), %r11
    leaq L_str_264(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $143, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -400(%rbp), %r10
    leaq -112(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -400(%rbp), %r10
    leaq -440(%rbp), %r11
    leaq L_str_265(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $15, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -400(%rbp), %r10
    leaq -352(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -400(%rbp), %r10
    leaq -456(%rbp), %r11
    leaq L_str_266(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $193, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -400(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
L_f122_b9967:
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f122_b9968:
L_f122_b9969:
    leaq -248(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f122_b9970:
L_f122_b9971:
    leaq -192(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f122_b9972:
    testq %r12, %r12
    je L_f122_b9974
L_f122_b9973:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f122_b9974:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_fnv1a_hash_str
.p2align 4
won_fnv1a_hash_str:
    subq $8, %rsp
    movq %rdi, %r8
L_f123_b1515:
    movabsq $-3750763034362895579, %r9
    xorl %r10d, %r10d
    movabsq $1099511628211, %r11
    movq %r9, %rdi
    movq %r10, %rsi
.p2align 5
L_f123_b1516:
    movq 8(%r8), %r9
    cmpq %r9, %rsi
    jae L_f123_b1518
L_f123_b1517:
    movq (%r8), %r9
    movzbq (%r9,%rsi,1), %r10
    xorq %r10, %rdi
    imulq %r11, %rdi
    addq $1, %rsi
    jmp L_f123_b1516
L_f123_b1518:
    movq %rdi, %rax
    addq $8, %rsp
    ret

.globl won_is_valid_pkg_name
.p2align 4
won_is_valid_pkg_name:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %r8
L_f124_b1519:
    movq 8(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movl $1, %r9d
    testq %r11, %r11
    je L_f124_b1520
    movq %r9, %r10
    jmp L_f124_b1521
L_f124_b1520:
    movq 8(%r8), %r9
    cmpq $64, %r9
    seta %al
    movzbq %al, %rdi
    movq %rdi, %r10
L_f124_b1521:
    testq %r10, %r10
    jne L_f124_b1522
L_f124_b1523:
    xorl %r9d, %r9d
    movq %r9, %r10
.p2align 5
L_f124_b1525:
    movq 8(%r8), %rdx
    cmpq %rdx, %r10
    jae L_f124_b1527
L_f124_b1526:
    movq (%r8), %rdx
    movzbq (%rdx,%r10,1), %rbx
    cmpq $97, %rbx
    setae %al
    movzbq %al, %r12
    xorl %edx, %edx
    testq %r12, %r12
    je L_f124_b1526_else
    jmp L_f124_b1528
L_f124_b1526_else:
    movq %rdx, %r13
    jmp L_f124_b1529
L_f124_b1528:
    cmpq $122, %rbx
    setbe %al
    movzbq %al, %r12
    movq %r12, %r13
L_f124_b1529:
    cmpq $48, %rbx
    setae %al
    movzbq %al, %r12
    xorl %edx, %edx
    testq %r12, %r12
    je L_f124_b1529_else
    jmp L_f124_b1530
L_f124_b1529_else:
    movq %rdx, %r9
    jmp L_f124_b1531
L_f124_b1530:
    cmpq $57, %rbx
    setbe %al
    movzbq %al, %r12
    movq %r12, %r9
L_f124_b1531:
    cmpq $95, %rbx
    sete %al
    movzbq %al, %r12
    movl $1, %edx
    testq %r12, %r12
    je L_f124_b1532
    movq %rdx, %r11
    jmp L_f124_b1533
L_f124_b1532:
    cmpq $45, %rbx
    sete %al
    movzbq %al, %r12
    movq %r12, %r11
L_f124_b1533:
    testq %r10, %r10
    jne L_f124_b1535
L_f124_b1534:
    movl $1, %edx
    testq %r13, %r13
    je L_f124_b1537
    movq %rdx, %rdi
    jmp L_f124_b1538
L_f124_b1535:
    movl $1, %edx
    testq %r13, %r13
    je L_f124_b1542
    movq %rdx, %rsi
    jmp L_f124_b1543
.p2align 5
L_f124_b1536:
    addq $1, %r10
    jmp L_f124_b1525
L_f124_b1537:
    movq %r9, %rdi
L_f124_b1538:
    testq %rdi, %rdi
    sete %al
    movzbq %al, %rdx
    testq %rdx, %rdx
    jne L_f124_b1539
L_f124_b1540:
    jmp L_f124_b1536
L_f124_b1542:
    movq %r9, %rsi
L_f124_b1543:
    movl $1, %edx
    testq %rsi, %rsi
    je L_f124_b1544
    movq %rdx, %rbx
    jmp L_f124_b1545
L_f124_b1544:
    movq %r11, %rbx
L_f124_b1545:
    testq %rbx, %rbx
    sete %al
    movzbq %al, %rdx
    testq %rdx, %rdx
    jne L_f124_b1546
L_f124_b1547:
    jmp L_f124_b1536
L_f124_b1522:
    xorl %eax, %eax
    popq %r13
    popq %r12
    popq %rbx
    ret
L_f124_b1527:
    movl $1, %eax
    popq %r13
    popq %r12
    popq %rbx
    ret
L_f124_b1539:
    xorl %eax, %eax
    popq %r13
    popq %r12
    popq %rbx
    ret
L_f124_b1546:
    xorl %eax, %eax
    popq %r13
    popq %r12
    popq %rbx
    ret

.globl won_has_unsafe_toml_char
.p2align 4
won_has_unsafe_toml_char:
    subq $8, %rsp
    movq %rdi, %r8
L_f125_b1549:
    xorl %r9d, %r9d
    movq %r9, %r10
.p2align 5
L_f125_b1550:
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jae L_f125_b1552
L_f125_b1551:
    movq (%r8), %r9
    movzbq (%r9,%r10,1), %r11
    cmpq $34, %r11
    sete %al
    movzbq %al, %rdi
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f125_b1553
    movq %r9, %rsi
    jmp L_f125_b1554
L_f125_b1553:
    cmpq $92, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f125_b1554:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f125_b1555
    movq %r9, %rdi
    jmp L_f125_b1556
L_f125_b1555:
    cmpq $10, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f125_b1556:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f125_b1557
    movq %r9, %rsi
    jmp L_f125_b1558
L_f125_b1557:
    cmpq $13, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f125_b1558:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f125_b1559
    movq %r9, %rdi
    jmp L_f125_b1560
L_f125_b1559:
    cmpq $91, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f125_b1560:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f125_b1561
    movq %r9, %rsi
    jmp L_f125_b1562
L_f125_b1561:
    cmpq $93, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f125_b1562:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f125_b1563
    movq %r9, %rdi
    jmp L_f125_b1564
L_f125_b1563:
    cmpq $47, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f125_b1564:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f125_b1565
    movq %r9, %rsi
    jmp L_f125_b1566
L_f125_b1565:
    cmpq $61, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f125_b1566:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f125_b1567
    movq %r9, %rdi
    jmp L_f125_b1568
L_f125_b1567:
    cmpq $123, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f125_b1568:
    movl $1, %r9d
    testq %rdi, %rdi
    je L_f125_b1569
    movq %r9, %rsi
    jmp L_f125_b1570
L_f125_b1569:
    cmpq $125, %r11
    sete %al
    movzbq %al, %rdi
    movq %rdi, %rsi
L_f125_b1570:
    movl $1, %r9d
    testq %rsi, %rsi
    je L_f125_b1571
    movq %r9, %rdi
    jmp L_f125_b1572
L_f125_b1571:
    cmpq $35, %r11
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f125_b1572:
    testq %rdi, %rdi
    jne L_f125_b1573
L_f125_b1574:
    addq $1, %r10
    jmp L_f125_b1550
L_f125_b1552:
    xorl %eax, %eax
    addq $8, %rsp
    ret
L_f125_b1573:
    movl $1, %eax
    addq $8, %rsp
    ret

.globl won_cmd_add
.p2align 4
won_cmd_add:
    pushq %rbp
    movq %rsp, %rbp
    subq $3216, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -3208(%rbp)
L_f126_b1576:
    movq -3208(%rbp), %rax
    movslq %eax, %rax
    movq %rax, -3216(%rbp)
    movq -3216(%rbp), %rax
    cmpq $3, %rax
    jl L_f126_b1577
L_f126_b1578:
    leaq -88(%rbp), %r13
    movq %r13, %rdi
    movl $2, %esi
    call won_arg_str
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -120(%rbp)
    leaq -144(%rbp), %r13
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -160(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -184(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -192(%rbp)
    leaq -216(%rbp), %r13
    leaq -232(%rbp), %r10
    leaq L_str_268(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -256(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -264(%rbp)
    leaq -288(%rbp), %r13
    leaq -304(%rbp), %r10
    leaq L_str_269(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    xorl %r8d, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -328(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -336(%rbp)
    leaq -360(%rbp), %r13
    leaq -376(%rbp), %r10
    leaq L_str_270(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -400(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -408(%rbp)
    leaq -432(%rbp), %r13
    leaq -448(%rbp), %r10
    leaq L_str_271(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -472(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -480(%rbp)
    leaq -504(%rbp), %r13
    leaq -520(%rbp), %r10
    leaq L_str_272(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    xorl %r8d, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -544(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -552(%rbp)
    xorl %r8d, %r8d
    movq %r8, -560(%rbp)
    xorl %r8d, %r8d
    movq %r8, -568(%rbp)
.p2align 5
L_f126_b1580:
    movq -560(%rbp), %r9
    leaq -112(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    jae L_f126_b1582
L_f126_b1581:
    movq -112(%rbp), %r10
    movq -560(%rbp), %r9
    movzbq (%r10,%r9,1), %r9
    cmpq $64, %r9
    jne L_f126_b1584
    jmp L_f126_b1583
.p2align 5
L_f126_b1582:
    movq -568(%rbp), %r9
    xorl %r10d, %r10d
    testq %r9, %r9
    je L_f126_b1582_else
    jmp L_f126_b1586
L_f126_b1582_else:
    movq %r10, %r8
    jmp L_f126_b1587
L_f126_b1583:
    movl $1, %r9d
    movq %r9, -568(%rbp)
    jmp L_f126_b1582
L_f126_b1584:
    movq -560(%rbp), %r9
    addq $1, %r9
    movq %r9, -560(%rbp)
    jmp L_f126_b1580
L_f126_b1586:
    movq -560(%rbp), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r11
    movq %r11, %r8
L_f126_b1587:
    xorl %r9d, %r9d
    testq %r8, %r8
    je L_f126_b1587_else
    jmp L_f126_b1588
L_f126_b1587_else:
    movq %r9, %r10
    jmp L_f126_b1589
L_f126_b1588:
    movq -560(%rbp), %r8
    addq $1, %r8
    leaq -112(%rbp), %r9
    movq 8(%r9), %r11
    cmpq %r11, %r8
    setb %al
    movzbq %al, %r9
    movq %r9, %r10
L_f126_b1589:
    testq %r10, %r10
    jne L_f126_b1590
L_f126_b1591:
.p2align 5
L_f126_b1592:
    movl $3, %r8d
    movq %r8, -632(%rbp)
    jmp L_f126_b1597
L_f126_b1593:
    xorl %r8d, %r8d
    movq %r8, -192(%rbp)
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f126_b1594:
    leaq -184(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -192(%rbp)
    leaq -624(%rbp), %r14
    movq -112(%rbp), %r9
    movq -560(%rbp), %r8
    leaq 1(%r8), %r11
    movq %r9, %r10
    addq %r11, %r10
    leaq -112(%rbp), %r9
    movq 8(%r9), %r11
    addq $1, %r8
    subq %r8, %r11
    movq %r14, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -264(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1595
L_f126_b1596:
    leaq -256(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -264(%rbp)
    jmp L_f126_b1592
.p2align 5
L_f126_b1597:
    movq -632(%rbp), %r8
    movslq %r8d, %r8
    cmpq -3216(%rbp), %r8
    jge L_f126_b1599
L_f126_b1598:
    leaq -656(%rbp), %r13
    movq -632(%rbp), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    call won_arg_str
    leaq -680(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -688(%rbp)
    leaq -680(%rbp), %r10
    leaq -704(%rbp), %r11
    leaq L_str_273(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1601
    jmp L_f126_b1600
L_f126_b1599:
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_is_valid_pkg_name
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f126_b1628
    jmp L_f126_b1627
L_f126_b1600:
    leaq -728(%rbp), %r13
    movq -680(%rbp), %r9
    leaq 10(%r9), %r10
    leaq -680(%rbp), %r8
    movq 8(%r8), %r9
    leaq -10(%r9), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -264(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1604
    jmp L_f126_b1603
L_f126_b1601:
    leaq -680(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_274(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1606
    jmp L_f126_b1605
.p2align 5
L_f126_b1602:
    movq -632(%rbp), %r8
    movslq %r8d, %r8
    addq $1, %r8
    movslq %r8d, %r8
    movq %r8, -632(%rbp)
    movq -688(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1626
    jmp L_f126_b1625
L_f126_b1604:
    leaq -256(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -264(%rbp)
    jmp L_f126_b1602
L_f126_b1605:
    leaq -768(%rbp), %r14
    movq -680(%rbp), %r9
    leaq 7(%r9), %r10
    leaq -680(%rbp), %r8
    movq 8(%r8), %r9
    leaq -7(%r9), %r11
    movq %r14, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -336(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1609
    jmp L_f126_b1608
L_f126_b1606:
    leaq -680(%rbp), %r10
    leaq -784(%rbp), %r11
    leaq L_str_275(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1611
    jmp L_f126_b1610
.p2align 5
L_f126_b1607:
    jmp L_f126_b1602
L_f126_b1609:
    leaq -328(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -336(%rbp)
    jmp L_f126_b1607
L_f126_b1610:
    leaq -808(%rbp), %r15
    movq -680(%rbp), %r9
    leaq 7(%r9), %r10
    leaq -680(%rbp), %r8
    movq 8(%r8), %r9
    leaq -7(%r9), %r11
    movq %r15, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -408(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1614
    jmp L_f126_b1613
L_f126_b1611:
    leaq -680(%rbp), %r10
    leaq -824(%rbp), %r11
    leaq L_str_276(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1616
    jmp L_f126_b1615
.p2align 5
L_f126_b1612:
    jmp L_f126_b1607
L_f126_b1614:
    leaq -400(%rbp), %r8
    movq %r8, %rdi
    movq %r15, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -408(%rbp)
    jmp L_f126_b1612
L_f126_b1615:
    leaq -848(%rbp), %rbx
    movq -680(%rbp), %r9
    leaq 6(%r9), %r10
    leaq -680(%rbp), %r8
    movq 8(%r8), %r9
    leaq -6(%r9), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -480(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1619
    jmp L_f126_b1618
L_f126_b1616:
    leaq -680(%rbp), %r10
    leaq -864(%rbp), %r11
    leaq L_str_277(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1621
    jmp L_f126_b1620
.p2align 5
L_f126_b1617:
    jmp L_f126_b1612
L_f126_b1619:
    leaq -472(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -480(%rbp)
    jmp L_f126_b1617
L_f126_b1621:
.p2align 5
L_f126_b1622:
    jmp L_f126_b1617
L_f126_b1624:
    leaq -544(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -552(%rbp)
    jmp L_f126_b1622
L_f126_b1626:
    jmp L_f126_b1597
L_f126_b1628:
    leaq -544(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f126_b1645
    jmp L_f126_b1644
L_f126_b1631:
    movq -480(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1632
L_f126_b1633:
    movq -408(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1634
L_f126_b1635:
    movq -336(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1636
L_f126_b1637:
    movq -264(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1638
L_f126_b1639:
    movq -192(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1640
L_f126_b1641:
    movq -120(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1643
    jmp L_f126_b1642
L_f126_b1645:
.p2align 5
L_f126_b1646:
    leaq -1552(%rbp), %rbx
    leaq -472(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r9
    leaq -1568(%rbp), %r11
    movq %r10, (%r11)
    movq %r9, 8(%r11)
    movq %rbx, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1592(%rbp), %r9
    movq %r9, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1600(%rbp)
    leaq -1592(%rbp), %r10
    leaq -1616(%rbp), %r11
    leaq L_str_288(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $9, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -1640(%rbp), %rbx
    leaq -472(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r9
    leaq -1656(%rbp), %r11
    movq %r10, (%r11)
    movq %r9, 8(%r11)
    movq %rbx, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1680(%rbp), %r9
    movq %r9, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1688(%rbp)
    leaq -1680(%rbp), %r10
    leaq -1704(%rbp), %r11
    leaq L_str_289(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $9, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_has_unsafe_toml_char
    movq %rax, %r9
    movl $1, %r10d
    testq %r9, %r9
    je L_f126_b1729
    movq %r10, %r8
    jmp L_f126_b1730
L_f126_b1647:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_282(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $24, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -184(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r12
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_283(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $24, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -544(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r12
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r9
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
    movq -992(%rbp), %r9
    testq %r9, %r9
    je L_f126_b1651
    jmp L_f126_b1650
L_f126_b1648:
    leaq -1128(%rbp), %r12
    leaq -984(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r9
    leaq -1144(%rbp), %r11
    movq %r10, (%r11)
    movq %r9, 8(%r11)
    movq %r12, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -1168(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1176(%rbp)
    leaq -1200(%rbp), %r12
    leaq -1168(%rbp), %r10
    leaq -1216(%rbp), %r11
    leaq L_str_284(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $4, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -1240(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1248(%rbp)
    leaq -1240(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    jbe L_f126_b1667
    jmp L_f126_b1666
L_f126_b1651:
    movq -552(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1652
L_f126_b1653:
    movq -480(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1654
L_f126_b1655:
    movq -408(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1656
L_f126_b1657:
    movq -336(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1658
L_f126_b1659:
    movq -264(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1660
L_f126_b1661:
    movq -192(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1662
L_f126_b1663:
    movq -120(%rbp), %r9
    testq %r9, %r9
    je L_f126_b1665
    jmp L_f126_b1664
L_f126_b1666:
    leaq -256(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    seta %al
    movzbq %al, %r11
    xorl %r9d, %r9d
    testq %r11, %r11
    je L_f126_b1666_else
    jmp L_f126_b1669
L_f126_b1666_else:
    movq %r9, %rbx
    jmp L_f126_b1670
L_f126_b1667:
.p2align 5
L_f126_b1668:
    movq -1248(%rbp), %r9
    testq %r9, %r9
    je L_f126_b1724
    jmp L_f126_b1723
L_f126_b1670:
    testq %rbx, %rbx
    jne L_f126_b1671
L_f126_b1672:
.p2align 5
L_f126_b1673:
    leaq -1240(%rbp), %r12
    movq -264(%rbp), %r9
    testq %r9, %r9
    je L_f126_b1722
    jmp L_f126_b1721
.p2align 5
L_f126_b1674:
    movq -1328(%rbp), %r9
    leaq -1312(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    jae L_f126_b1676
L_f126_b1675:
    movq -1312(%rbp), %r10
    movq -1328(%rbp), %r9
    movzbq (%r10,%r9,1), %r9
    cmpq $46, %r9
    jne L_f126_b1678
    jmp L_f126_b1677
.p2align 5
L_f126_b1676:
    leaq -1360(%rbp), %r13
    movq -1312(%rbp), %r10
    movq -1328(%rbp), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -1384(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1392(%rbp)
    xorl %r9d, %r9d
    movq %r9, -1400(%rbp)
    jmp L_f126_b1680
L_f126_b1677:
    jmp L_f126_b1676
L_f126_b1678:
    movq -1328(%rbp), %r9
    addq $1, %r9
    movq %r9, -1328(%rbp)
    jmp L_f126_b1674
.p2align 5
L_f126_b1680:
    movq -1400(%rbp), %r9
    leaq -1240(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    jae L_f126_b1682
L_f126_b1681:
    movq -1240(%rbp), %r10
    movq -1400(%rbp), %r9
    movzbq (%r10,%r9,1), %r9
    cmpq $46, %r9
    jne L_f126_b1684
    jmp L_f126_b1683
.p2align 5
L_f126_b1682:
    leaq -1432(%rbp), %r13
    movq -1240(%rbp), %r10
    movq -1400(%rbp), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -1456(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1464(%rbp)
    leaq -1456(%rbp), %r10
    leaq -1384(%rbp), %r9
    leaq 8(%r9), %rdi
    movq (%r9), %r11
    movq (%rdi), %r9
    leaq -1480(%rbp), %r13
    movq %r11, (%r13)
    movq %r9, 8(%r13)
    movq %r10, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f126_b1687
    jmp L_f126_b1686
L_f126_b1683:
    jmp L_f126_b1682
L_f126_b1684:
    movq -1400(%rbp), %r9
    addq $1, %r9
    movq %r9, -1400(%rbp)
    jmp L_f126_b1680
L_f126_b1687:
    movq -1464(%rbp), %r9
    testq %r9, %r9
    je L_f126_b1716
    jmp L_f126_b1715
L_f126_b1690:
    movq -1392(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1691
L_f126_b1692:
    movq -1320(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1693
L_f126_b1694:
    movq -1248(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1695
L_f126_b1696:
    movq -1176(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1697
L_f126_b1698:
    movq -992(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1699
L_f126_b1700:
    movq -552(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1701
L_f126_b1702:
    movq -480(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1703
L_f126_b1704:
    movq -408(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1705
L_f126_b1706:
    movq -336(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1707
L_f126_b1708:
    movq -264(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1709
L_f126_b1710:
    movq -192(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1711
L_f126_b1712:
    movq -120(%rbp), %r9
    testq %r9, %r9
    je L_f126_b1714
    jmp L_f126_b1713
L_f126_b1716:
    movq -1392(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1717
L_f126_b1718:
    movq -1320(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1719
L_f126_b1720:
    jmp L_f126_b1673
L_f126_b1722:
    leaq -256(%rbp), %r9
    xorl %r10d, %r10d
    movq %r10, -1248(%rbp)
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -264(%rbp)
    jmp L_f126_b1668
L_f126_b1724:
    movq -1176(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1725
L_f126_b1726:
    movq -992(%rbp), %r9
    testq %r9, %r9
    jne L_f126_b1727
L_f126_b1728:
    jmp L_f126_b1646
L_f126_b1730:
    movl $1, %r9d
    testq %r8, %r8
    je L_f126_b1731
    movq %r9, %r10
L_f126_b1732:
    movl $1, %r8d
    testq %r10, %r10
    je L_f126_b1733
    movq %r8, %r9
L_f126_b1734:
    testq %r9, %r9
    je L_f126_b1736
L_f126_b1735:
    leaq -1720(%rbp), %r8
    leaq L_str_290(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $84, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -1688(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1739
    jmp L_f126_b1738
L_f126_b1736:
    leaq -1744(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1768(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1776(%rbp)
    leaq -1592(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1792(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1757
    jmp L_f126_b1756
L_f126_b1739:
    movq -1600(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1740
L_f126_b1741:
    movq -552(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1742
L_f126_b1743:
    movq -480(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1744
L_f126_b1745:
    movq -408(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1746
L_f126_b1747:
    movq -336(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1748
L_f126_b1749:
    movq -264(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1750
L_f126_b1751:
    movq -192(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1752
L_f126_b1753:
    movq -120(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1755
    jmp L_f126_b1754
L_f126_b1756:
    leaq -1816(%rbp), %rbx
    leaq -1592(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1832(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    movq -1776(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1760
    jmp L_f126_b1759
L_f126_b1757:
    leaq -1768(%rbp), %r10
    leaq -1848(%rbp), %r11
    leaq L_str_291(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $100, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
.p2align 5
L_f126_b1758:
    leaq -1768(%rbp), %r10
    leaq -1864(%rbp), %r11
    leaq L_str_292(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_contains
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f126_b1762
    jmp L_f126_b1761
L_f126_b1760:
    leaq -1768(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1776(%rbp)
    jmp L_f126_b1758
L_f126_b1762:
L_f126_b1763:
    leaq -1768(%rbp), %r10
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1896(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -1912(%rbp), %r11
    leaq L_str_294(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -1928(%rbp), %r11
    leaq L_str_295(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1944(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -1960(%rbp), %r11
    leaq L_str_296(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -328(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    ja L_f126_b1764
L_f126_b1765:
L_f126_b1766:
    leaq -1768(%rbp), %r10
    leaq -2024(%rbp), %r11
    leaq L_str_299(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -400(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2040(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -2056(%rbp), %r11
    leaq L_str_300(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -2072(%rbp), %r11
    leaq L_str_301(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1592(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -2088(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1768(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2104(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -2136(%rbp), %rbx
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -2152(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -2176(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -2184(%rbp)
    leaq -2176(%rbp), %r10
    leaq -2200(%rbp), %r11
    leaq L_str_302(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2176(%rbp), %r10
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2216(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2176(%rbp), %r10
    leaq -2232(%rbp), %r11
    leaq L_str_303(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2176(%rbp), %r10
    leaq -400(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2248(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -328(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f126_b1766_else
    jmp L_f126_b1767
L_f126_b1766_else:
    movq %r8, %r9
L_f126_b1768:
    testq %r9, %r9
    jne L_f126_b1769
L_f126_b1770:
L_f126_b1771:
    leaq -2176(%rbp), %r10
    movq %r10, %rdi
    call won_fnv1a_hash_str
    movq %rax, %r8
    movq %r8, -2360(%rbp)
    leaq -2384(%rbp), %rbx
    leaq -2176(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -2400(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_crypto_sha256__sha256_str
    leaq -2424(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -2432(%rbp)
    leaq -2456(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -2480(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -2488(%rbp)
    leaq -1680(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -2504(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1775
L_f126_b1774:
    leaq -2528(%rbp), %rbx
    leaq -1680(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -2544(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    movq -2488(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1778
    jmp L_f126_b1777
L_f126_b1775:
    leaq -2480(%rbp), %r10
    leaq -2560(%rbp), %r11
    leaq L_str_305(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $49, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
.p2align 5
L_f126_b1776:
    leaq -2480(%rbp), %r10
    leaq -2576(%rbp), %r11
    leaq L_str_306(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2592(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -2608(%rbp), %r11
    leaq L_str_307(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2624(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -2640(%rbp), %r11
    leaq L_str_308(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -400(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2656(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -2672(%rbp), %r11
    leaq L_str_309(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $22, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -2424(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2688(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -2704(%rbp), %r11
    leaq L_str_310(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    movq -2360(%rbp), %r8
    movabsq $9223372036854775807, %r9
    andq %r9, %r8
    movq %r8, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -2480(%rbp), %r10
    leaq -2720(%rbp), %r11
    leaq L_str_311(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1680(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -2736(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -2480(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2752(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -2776(%rbp), %r10
    leaq L_str_312(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -3208(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f126_b1780
    jmp L_f126_b1779
L_f126_b1778:
    leaq -2480(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -2488(%rbp)
    jmp L_f126_b1776
L_f126_b1779:
    leaq -2800(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -2824(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -2824(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -2824(%rbp), %r10
    leaq -2848(%rbp), %r11
    leaq L_str_313(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $71, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2824(%rbp), %r10
    leaq -184(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -2824(%rbp), %r10
    leaq -2864(%rbp), %r11
    leaq L_str_314(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2824(%rbp), %r10
    leaq -256(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -2824(%rbp), %r10
    leaq -2880(%rbp), %r11
    leaq L_str_315(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2824(%rbp), %r10
    leaq -400(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -2824(%rbp), %r10
    leaq -2896(%rbp), %r11
    leaq L_str_316(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2824(%rbp), %r10
    leaq -1680(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -2824(%rbp), %r10
    leaq -2912(%rbp), %r11
    leaq L_str_317(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2824(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    movq -2824(%rbp), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -2824(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1781
L_f126_b1780:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_318(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $15, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_319(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_320(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $7, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -400(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_321(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $13, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
L_f126_b1781:
    movq -2488(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1784
L_f126_b1785:
    movq -2432(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1786
L_f126_b1787:
    movq -2184(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1788
L_f126_b1789:
    movq -1776(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1790
L_f126_b1791:
    movq -1688(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1792
L_f126_b1793:
    movq -1600(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1794
L_f126_b1795:
    movq -552(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1796
L_f126_b1797:
    movq -480(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1798
L_f126_b1799:
    movq -408(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1800
L_f126_b1801:
    movq -336(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1802
L_f126_b1803:
    movq -264(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1804
L_f126_b1805:
    movq -192(%rbp), %r8
    testq %r8, %r8
    jne L_f126_b1806
L_f126_b1807:
    movq -120(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1809
    jmp L_f126_b1808
L_f126_b1577:
    leaq -64(%rbp), %r8
    leaq L_str_267(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $35, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f126_b1590:
    leaq -600(%rbp), %r13
    movq -112(%rbp), %r10
    movq -560(%rbp), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -192(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1594
    jmp L_f126_b1593
L_f126_b1595:
    xorl %r8d, %r8d
    movq %r8, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1596
L_f126_b1603:
    xorl %r8d, %r8d
    movq %r8, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1604
L_f126_b1608:
    xorl %r8d, %r8d
    movq %r8, -336(%rbp)
    leaq -328(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1609
L_f126_b1613:
    xorl %r8d, %r8d
    movq %r8, -408(%rbp)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1614
L_f126_b1618:
    xorl %r8d, %r8d
    movq %r8, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1619
L_f126_b1620:
    leaq -888(%rbp), %r12
    movq -680(%rbp), %r9
    leaq 11(%r9), %r10
    leaq -680(%rbp), %r8
    movq 8(%r8), %r9
    leaq -11(%r9), %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -552(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1624
L_f126_b1623:
    xorl %r8d, %r8d
    movq %r8, -552(%rbp)
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1624
L_f126_b1625:
    xorl %r8d, %r8d
    movq %r8, -688(%rbp)
    leaq -680(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1626
L_f126_b1627:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_278(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $37, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_279(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
    movq -552(%rbp), %r8
    testq %r8, %r8
    je L_f126_b1631
L_f126_b1630:
    xorl %r8d, %r8d
    movq %r8, -552(%rbp)
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1631
L_f126_b1632:
    xorl %r8d, %r8d
    movq %r8, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1633
L_f126_b1634:
    xorl %r8d, %r8d
    movq %r8, -408(%rbp)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1635
L_f126_b1636:
    xorl %r8d, %r8d
    movq %r8, -336(%rbp)
    leaq -328(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1637
L_f126_b1638:
    xorl %r8d, %r8d
    movq %r8, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1639
L_f126_b1640:
    xorl %r8d, %r8d
    movq %r8, -192(%rbp)
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1641
L_f126_b1642:
    xorl %r8d, %r8d
    movq %r8, -120(%rbp)
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f126_b1643:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f126_b1644:
    leaq -944(%rbp), %rbx
    leaq -544(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -960(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -984(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -992(%rbp)
    leaq -984(%rbp), %r10
    leaq -1008(%rbp), %r11
    leaq L_str_280(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -984(%rbp), %r10
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1024(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -984(%rbp), %r10
    leaq -1040(%rbp), %r11
    leaq L_str_281(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -984(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1056(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f126_b1648
    jmp L_f126_b1647
L_f126_b1650:
    xorl %r9d, %r9d
    movq %r9, -992(%rbp)
    leaq -984(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1651
L_f126_b1652:
    xorl %r9d, %r9d
    movq %r9, -552(%rbp)
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1653
L_f126_b1654:
    xorl %r9d, %r9d
    movq %r9, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1655
L_f126_b1656:
    xorl %r9d, %r9d
    movq %r9, -408(%rbp)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1657
L_f126_b1658:
    xorl %r9d, %r9d
    movq %r9, -336(%rbp)
    leaq -328(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1659
L_f126_b1660:
    xorl %r9d, %r9d
    movq %r9, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1661
L_f126_b1662:
    xorl %r9d, %r9d
    movq %r9, -192(%rbp)
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1663
L_f126_b1664:
    xorl %r9d, %r9d
    movq %r9, -120(%rbp)
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f126_b1665:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f126_b1669:
    leaq -256(%rbp), %r10
    leaq -1264(%rbp), %r11
    leaq L_str_285(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r9
    movq %r9, %rbx
    jmp L_f126_b1670
L_f126_b1671:
    leaq -1288(%rbp), %r12
    movq -256(%rbp), %r10
    leaq 1(%r10), %r10
    leaq -256(%rbp), %r9
    movq 8(%r9), %r11
    subq $1, %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -1312(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1320(%rbp)
    xorl %r9d, %r9d
    movq %r9, -1328(%rbp)
    jmp L_f126_b1674
L_f126_b1686:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r13
    leaq L_str_286(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $32, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -1240(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r14
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_287(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $18, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -256(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r14
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r14
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r9
    movq %r14, %rdi
    xorl %eax, %eax
    call puts
    movq -1464(%rbp), %r9
    testq %r9, %r9
    je L_f126_b1690
L_f126_b1689:
    xorl %r9d, %r9d
    movq %r9, -1464(%rbp)
    leaq -1456(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1690
L_f126_b1691:
    xorl %r9d, %r9d
    movq %r9, -1392(%rbp)
    leaq -1384(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1692
L_f126_b1693:
    xorl %r9d, %r9d
    movq %r9, -1320(%rbp)
    leaq -1312(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1694
L_f126_b1695:
    xorl %r9d, %r9d
    movq %r9, -1248(%rbp)
    leaq -1240(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1696
L_f126_b1697:
    xorl %r9d, %r9d
    movq %r9, -1176(%rbp)
    leaq -1168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1698
L_f126_b1699:
    xorl %r9d, %r9d
    movq %r9, -992(%rbp)
    leaq -984(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1700
L_f126_b1701:
    xorl %r9d, %r9d
    movq %r9, -552(%rbp)
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1702
L_f126_b1703:
    xorl %r9d, %r9d
    movq %r9, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1704
L_f126_b1705:
    xorl %r9d, %r9d
    movq %r9, -408(%rbp)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1706
L_f126_b1707:
    xorl %r9d, %r9d
    movq %r9, -336(%rbp)
    leaq -328(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1708
L_f126_b1709:
    xorl %r9d, %r9d
    movq %r9, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1710
L_f126_b1711:
    xorl %r9d, %r9d
    movq %r9, -192(%rbp)
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1712
L_f126_b1713:
    xorl %r9d, %r9d
    movq %r9, -120(%rbp)
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f126_b1714:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f126_b1715:
    xorl %r9d, %r9d
    movq %r9, -1464(%rbp)
    leaq -1456(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1716
L_f126_b1717:
    xorl %r9d, %r9d
    movq %r9, -1392(%rbp)
    leaq -1384(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1718
L_f126_b1719:
    xorl %r9d, %r9d
    movq %r9, -1320(%rbp)
    leaq -1312(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1720
L_f126_b1721:
    xorl %r9d, %r9d
    movq %r9, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1722
L_f126_b1723:
    xorl %r9d, %r9d
    movq %r9, -1248(%rbp)
    leaq -1240(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1724
L_f126_b1725:
    xorl %r9d, %r9d
    movq %r9, -1176(%rbp)
    leaq -1168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1726
L_f126_b1727:
    xorl %r9d, %r9d
    movq %r9, -992(%rbp)
    leaq -984(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1728
L_f126_b1729:
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_has_unsafe_toml_char
    movq %rax, %r9
    movq %r9, %r8
    jmp L_f126_b1730
L_f126_b1731:
    leaq -328(%rbp), %r11
    movq %r11, %rdi
    call won_has_unsafe_toml_char
    movq %rax, %r8
    movq %r8, %r10
    jmp L_f126_b1732
L_f126_b1733:
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_has_unsafe_toml_char
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f126_b1734
L_f126_b1738:
    xorl %r8d, %r8d
    movq %r8, -1688(%rbp)
    leaq -1680(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1739
L_f126_b1740:
    xorl %r8d, %r8d
    movq %r8, -1600(%rbp)
    leaq -1592(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1741
L_f126_b1742:
    xorl %r8d, %r8d
    movq %r8, -552(%rbp)
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1743
L_f126_b1744:
    xorl %r8d, %r8d
    movq %r8, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1745
L_f126_b1746:
    xorl %r8d, %r8d
    movq %r8, -408(%rbp)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1747
L_f126_b1748:
    xorl %r8d, %r8d
    movq %r8, -336(%rbp)
    leaq -328(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1749
L_f126_b1750:
    xorl %r8d, %r8d
    movq %r8, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1751
L_f126_b1752:
    xorl %r8d, %r8d
    movq %r8, -192(%rbp)
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1753
L_f126_b1754:
    xorl %r8d, %r8d
    movq %r8, -120(%rbp)
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f126_b1755:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f126_b1759:
    xorl %r8d, %r8d
    movq %r8, -1776(%rbp)
    leaq -1768(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1760
L_f126_b1761:
    leaq -1768(%rbp), %r10
    leaq -1880(%rbp), %r11
    leaq L_str_293(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $16, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f126_b1763
L_f126_b1764:
    leaq -1768(%rbp), %r10
    leaq -1976(%rbp), %r11
    leaq L_str_297(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -328(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1992(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1768(%rbp), %r10
    leaq -2008(%rbp), %r11
    leaq L_str_298(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f126_b1766
L_f126_b1767:
    leaq -328(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r10
    movq (%r11), %r8
    leaq -2264(%rbp), %r11
    movq %r10, (%r11)
    movq %r8, 8(%r11)
    movq %r11, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f126_b1768
L_f126_b1769:
    leaq -2288(%rbp), %rbx
    leaq -328(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -2304(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -2328(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -2176(%rbp), %r10
    leaq -2352(%rbp), %r11
    leaq L_str_304(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2176(%rbp), %r10
    movq -2328(%rbp), %r11
    leaq -2328(%rbp), %r8
    movq 8(%r8), %rbx
    movq %r10, %rdi
    movq %r11, %rsi
    movq %rbx, %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    leaq -2328(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1771
L_f126_b1777:
    xorl %r8d, %r8d
    movq %r8, -2488(%rbp)
    leaq -2480(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1778
L_f126_b1784:
    xorl %r8d, %r8d
    movq %r8, -2488(%rbp)
    leaq -2480(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1785
L_f126_b1786:
    xorl %r8d, %r8d
    movq %r8, -2432(%rbp)
    leaq -2424(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1787
L_f126_b1788:
    xorl %r8d, %r8d
    movq %r8, -2184(%rbp)
    leaq -2176(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1789
L_f126_b1790:
    xorl %r8d, %r8d
    movq %r8, -1776(%rbp)
    leaq -1768(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1791
L_f126_b1792:
    xorl %r8d, %r8d
    movq %r8, -1688(%rbp)
    leaq -1680(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1793
L_f126_b1794:
    xorl %r8d, %r8d
    movq %r8, -1600(%rbp)
    leaq -1592(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1795
L_f126_b1796:
    xorl %r8d, %r8d
    movq %r8, -552(%rbp)
    leaq -544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1797
L_f126_b1798:
    xorl %r8d, %r8d
    movq %r8, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1799
L_f126_b1800:
    xorl %r8d, %r8d
    movq %r8, -408(%rbp)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1801
L_f126_b1802:
    xorl %r8d, %r8d
    movq %r8, -336(%rbp)
    leaq -328(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1803
L_f126_b1804:
    xorl %r8d, %r8d
    movq %r8, -264(%rbp)
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1805
L_f126_b1806:
    xorl %r8d, %r8d
    movq %r8, -192(%rbp)
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f126_b1807
L_f126_b1808:
    xorl %r8d, %r8d
    movq %r8, -120(%rbp)
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f126_b1809:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_toml_extract_quoted
.p2align 4
won_toml_extract_quoted:
    pushq %rbp
    movq %rsp, %rbp
    subq $704, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -624(%rbp)
    movq %rsi, %r12
    movq %rdx, %r8
L_f127_b10358:
    leaq -64(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    xorl %r8d, %r8d
    movq %r8, -672(%rbp)
.p2align 5
L_f127_b10359:
    movq 8(%r12), %r8
    movq -672(%rbp), %rax
    cmpq %r8, %rax
    jae L_f127_b10361
L_f127_b10360:
    movq -672(%rbp), %r14
.p2align 5
L_f127_b10362:
    movq 8(%r12), %r8
    cmpq %r8, %r14
    jae L_f127_b10364
L_f127_b10363:
    movq (%r12), %r8
    movzbq (%r8,%r14,1), %r9
    cmpq $10, %r9
    jne L_f127_b10396
    jmp L_f127_b10395
.p2align 5
L_f127_b10364:
    leaq -112(%rbp), %rax
    movq %rax, -640(%rbp)
    movq (%r12), %r8
    movq %r8, %rax
    movq -672(%rbp), %rcx
    addq %rcx, %rax
    movq %rax, -632(%rbp)
    movq %r14, %rbx
    subq -672(%rbp), %rbx
    leaq -328(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -352(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -352(%rbp), %r15
    movq %r15, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f127_b10368
L_f127_b10367:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f127_b10373
L_f127_b10368:
    testq %rbx, %rbx
    ja L_f127_b10370
L_f127_b10371:
L_f127_b10372:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f127_b10373:
    leaq -352(%rbp), %r8
    movq -640(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -136(%rbp), %r8
    movq %r8, %rdi
    movq -640(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -168(%rbp), %rbx
    leaq -136(%rbp), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -192(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -192(%rbp), %r8
    leaq -64(%rbp), %r9
    leaq -432(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -432(%rbp), %r9
    movq 8(%r9), %r10
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jbe L_f127_b10384
L_f127_b10383:
    xorl %r9d, %r9d
    movq %r9, %r11
    jmp L_f127_b10394
L_f127_b10384:
    movq (%r8), %rbx
    movq -432(%rbp), %r15
    cmpq %r10, %r10
    je L_f127_b10388
L_f127_b10387:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f127_b10393
L_f127_b10388:
    testq %r10, %r10
    jne L_f127_b10391
L_f127_b10390:
    movl $1, %r8d
    movq %r8, %r9
L_f127_b10393:
    movq %r9, %r11
L_f127_b10394:
    testq %r11, %r11
    je L_f127_b10399
    jmp L_f127_b10398
L_f127_b10395:
    jmp L_f127_b10364
L_f127_b10396:
    addq $1, %r14
    jmp L_f127_b10362
L_f127_b10398:
    xorl %r8d, %r8d
    xorl %ebx, %ebx
    movq %r8, %r15
    jmp L_f127_b10401
L_f127_b10399:
.p2align 5
L_f127_b10400:
    movq %r14, %rax
    addq $1, %rax
    movq %rax, -656(%rbp)
    leaq -192(%rbp), %rax
    movq %rax, -664(%rbp)
    movq -664(%rbp), %rax
    movq 16(%rax), %r8
    testq %r8, %r8
    jbe L_f127_b10450
    jmp L_f127_b10449
.p2align 5
L_f127_b10401:
    leaq -192(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r15
    setb %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f127_b10401_else
    jmp L_f127_b10402
L_f127_b10401_else:
    movq %rbx, %r9
    jmp L_f127_b10403
L_f127_b10402:
    movq -192(%rbp), %r10
    movzbq (%r10,%r15,1), %r8
    cmpq $34, %r8
    jne L_f127_b10405
    jmp L_f127_b10404
.p2align 5
L_f127_b10403:
    testq %r9, %r9
    je L_f127_b10408
    jmp L_f127_b10407
L_f127_b10404:
    movl $1, %r9d
    jmp L_f127_b10403
L_f127_b10405:
    addq $1, %r15
    jmp L_f127_b10401
L_f127_b10407:
    leaq 1(%r15), %r9
    movq %r9, %r13
    jmp L_f127_b10410
L_f127_b10408:
.p2align 5
L_f127_b10409:
    jmp L_f127_b10400
.p2align 5
L_f127_b10410:
    leaq -192(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r13
    jae L_f127_b10412
L_f127_b10411:
    movq -192(%rbp), %r9
    movzbq (%r9,%r13,1), %r8
    cmpq $34, %r8
    jne L_f127_b10431
    jmp L_f127_b10413
L_f127_b10412:
    jmp L_f127_b10409
L_f127_b10416:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f127_b10422
L_f127_b10417:
    movq -696(%rbp), %rax
    testq %rax, %rax
    ja L_f127_b10419
L_f127_b10420:
L_f127_b10421:
    movq -704(%rbp), %rax
    movq (%rax), %r8
    movq -704(%rbp), %rax
    movq 8(%rax), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f127_b10422:
    leaq -536(%rbp), %r8
    movq -680(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq -624(%rbp), %rdi
    movq -680(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -192(%rbp), %rax
    movq %rax, -648(%rbp)
    movq -648(%rbp), %rax
    movq 16(%rax), %r8
    testq %r8, %r8
    jbe L_f127_b10436
    jmp L_f127_b10435
L_f127_b10431:
    addq $1, %r13
    jmp L_f127_b10410
L_f127_b10436:
L_f127_b10437:
    leaq -136(%rbp), %rbx
L_f127_b10441:
    movq 16(%rbx), %r8
    testq %r8, %r8
    ja L_f127_b10442
L_f127_b10443:
L_f127_b10444:
L_f127_b10445:
    jmp L_f127_b10446
L_f127_b10450:
L_f127_b10451:
L_f127_b10452:
L_f127_b10453:
L_f127_b10454:
    leaq -136(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f127_b10455:
    movq -656(%rbp), %rax
    movq %rax, -672(%rbp)
    jmp L_f127_b10359
L_f127_b10361:
    movq -624(%rbp), %rax
    movq $0, (%rax)
    movl $8, %r8d
    movq -624(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    movl $16, %r8d
    movq -624(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f127_b10370:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -632(%rbp), %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %rbx, %r8
    movq %r8, 8(%r15)
    jmp L_f127_b10372
L_f127_b10391:
    movq %rbx, %rdi
    movq %r15, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r9
    jmp L_f127_b10393
L_f127_b10413:
    leaq -264(%rbp), %rax
    movq %rax, -680(%rbp)
    movq -192(%rbp), %r9
    leaq 1(%r15), %r10
    movq %r9, %rax
    addq %r10, %rax
    movq %rax, -688(%rbp)
    leaq 1(%r15), %r9
    movq %r13, %rax
    subq %r9, %rax
    movq %rax, -696(%rbp)
    leaq -512(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -536(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -536(%rbp), %rax
    movq %rax, -704(%rbp)
    movq -704(%rbp), %rdi
    movq -696(%rbp), %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f127_b10417
    jmp L_f127_b10416
L_f127_b10419:
    movq -704(%rbp), %rax
    movq (%rax), %r8
    movq -704(%rbp), %rax
    movq 8(%rax), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -688(%rbp), %rsi
    movq -696(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq -704(%rbp), %rax
    movq 8(%rax), %r8
    addq -696(%rbp), %r8
    movq -704(%rbp), %rax
    movq %r8, 8(%rax)
    jmp L_f127_b10421
L_f127_b10435:
    movq -648(%rbp), %rax
    movq (%rax), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq -648(%rbp), %rax
    movq $0, (%rax)
    movl $8, %r8d
    movq -648(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    movl $16, %r8d
    movq -648(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    jmp L_f127_b10437
L_f127_b10442:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %rbx
    movq $0, (%rbx)
    jmp L_f127_b10444
L_f127_b10446:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f127_b10449:
    movq -664(%rbp), %rax
    movq (%rax), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq -664(%rbp), %rax
    movq $0, (%rax)
    movl $8, %r8d
    movq -664(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    movl $16, %r8d
    movq -664(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    jmp L_f127_b10451

.globl won_cmd_publish
.p2align 4
won_cmd_publish:
    pushq %rbp
    movq %rsp, %rbp
    subq $1856, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1824(%rbp)
L_f128_b1846:
    leaq -72(%rbp), %r12
    leaq -88(%rbp), %r10
    leaq L_str_322(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1816(%rbp)
    leaq -144(%rbp), %r13
    leaq -160(%rbp), %r10
    leaq L_str_323(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -184(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movl $2, %r9d
    movq -1824(%rbp), %rax
    movslq %eax, %rax
    movq %rax, -1832(%rbp)
    movq -1816(%rbp), %r14
    movq %r8, %r15
    movq %r9, %r12
.p2align 5
L_f128_b1847:
    movq %r12, %rax
    movslq %eax, %rax
    movq %rax, -1848(%rbp)
    movq -1848(%rbp), %rax
    movq -1832(%rbp), %rcx
    cmpq %rcx, %rax
    jge L_f128_b1849
L_f128_b1848:
    leaq -224(%rbp), %rbx
    movq %rbx, %rdi
    movq %r12, %rsi
    call won_arg_str
    leaq -248(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -248(%rbp), %r10
    leaq -272(%rbp), %r11
    leaq L_str_324(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f128_b1851
    jmp L_f128_b1850
L_f128_b1849:
    leaq -360(%rbp), %rbx
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -376(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -400(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -400(%rbp), %r10
    leaq -424(%rbp), %r11
    leaq L_str_326(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -400(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -440(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f128_b1863
    jmp L_f128_b1862
L_f128_b1850:
    leaq -296(%rbp), %r13
    movq -248(%rbp), %r9
    leaq 6(%r9), %r10
    leaq -248(%rbp), %r8
    movq 8(%r8), %r9
    leaq -6(%r9), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    testq %r14, %r14
    je L_f128_b1854
    jmp L_f128_b1853
L_f128_b1851:
    leaq -248(%rbp), %r10
    leaq -312(%rbp), %r11
    leaq L_str_325(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f128_b1856
    jmp L_f128_b1855
.p2align 5
L_f128_b1852:
    movq -1848(%rbp), %rax
    addq $1, %rax
    movq %rax, %r9
    movslq %r9d, %r12
    leaq -248(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1847
L_f128_b1854:
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r14d
    jmp L_f128_b1852
L_f128_b1856:
.p2align 5
L_f128_b1857:
    jmp L_f128_b1852
L_f128_b1859:
    leaq -184(%rbp), %r8
    movq %r8, %rdi
    movq -1840(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r15d
    jmp L_f128_b1857
L_f128_b1862:
    leaq -456(%rbp), %r8
    leaq L_str_327(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $37, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    testq %r15, %r15
    je L_f128_b1868
    jmp L_f128_b1867
L_f128_b1863:
    leaq -480(%rbp), %r12
    leaq -400(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -496(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -520(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -552(%rbp), %r12
    leaq -520(%rbp), %r10
    leaq -568(%rbp), %r11
    leaq L_str_328(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_toml_extract_quoted
    leaq -592(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -624(%rbp), %r12
    leaq -520(%rbp), %r10
    leaq -640(%rbp), %r11
    leaq L_str_329(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_toml_extract_quoted
    leaq -664(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r12d
    leaq -592(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jne L_f128_b1872
    jmp L_f128_b1871
L_f128_b1868:
    testq %r14, %r14
    je L_f128_b1870
    jmp L_f128_b1869
L_f128_b1872:
    leaq -664(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jne L_f128_b1887
    jmp L_f128_b1886
L_f128_b1883:
    testq %r14, %r14
    je L_f128_b1885
    jmp L_f128_b1884
L_f128_b1887:
    movq %r12, %rbx
L_f128_b1888:
    leaq -592(%rbp), %r10
    movq %r10, %rdi
    call won_is_valid_pkg_name
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f128_b1891
    movq %r8, %r10
L_f128_b1892:
    testq %r10, %r10
    jne L_f128_b1893
L_f128_b1894:
L_f128_b1895:
    leaq -768(%rbp), %r13
    leaq -520(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -784(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -808(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -840(%rbp), %r13
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -856(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -880(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -880(%rbp), %r10
    leaq -904(%rbp), %r11
    leaq L_str_333(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -880(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -920(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    je L_f128_b1909
    jmp L_f128_b1908
L_f128_b1897:
L_f128_b1898:
    leaq -592(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1899:
L_f128_b1900:
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1901:
L_f128_b1902:
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1903:
    testq %r15, %r15
    jne L_f128_b1904
L_f128_b1905:
    testq %r14, %r14
    je L_f128_b1907
    jmp L_f128_b1906
L_f128_b1909:
.p2align 5
L_f128_b1910:
    leaq -1016(%rbp), %r12
    leaq -808(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1032(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_crypto_sha256__sha256_str
    leaq -1056(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1088(%rbp), %r12
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1104(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1128(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1136(%rbp)
    leaq -1128(%rbp), %r10
    leaq -1152(%rbp), %r11
    leaq L_str_334(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -184(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1168(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__mkdir_all
    movq %rax, %r8
    leaq -1128(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1192(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__mkdir_all
    movq %rax, %r8
    leaq -1224(%rbp), %r12
    leaq -1128(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1240(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1264(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1272(%rbp)
    leaq -1264(%rbp), %r10
    leaq -1288(%rbp), %r11
    leaq L_str_335(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1264(%rbp), %r10
    leaq -592(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1304(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1264(%rbp), %r10
    leaq -1320(%rbp), %r11
    leaq L_str_336(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1344(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1368(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1376(%rbp)
    leaq -1368(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1368(%rbp), %r10
    leaq -1392(%rbp), %r11
    leaq L_str_337(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1368(%rbp), %r10
    leaq -592(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1368(%rbp), %r10
    leaq -1408(%rbp), %r11
    leaq L_str_338(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1368(%rbp), %r10
    leaq -664(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1368(%rbp), %r10
    leaq -1424(%rbp), %r11
    leaq L_str_339(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $28, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1368(%rbp), %r10
    leaq -1056(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1368(%rbp), %r10
    leaq -1440(%rbp), %r11
    leaq L_str_340(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $16, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1368(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1368(%rbp), %r10
    movq %r10, %rdi
    movl $10, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1264(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1456(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1368(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1472(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -1496(%rbp), %r10
    leaq L_str_341(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1824(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f128_b1914
    jmp L_f128_b1913
L_f128_b1911:
    leaq -984(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1912:
    jmp L_f128_b1910
L_f128_b1913:
    leaq -1520(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1544(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1544(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1544(%rbp), %r10
    leaq -1568(%rbp), %r11
    leaq L_str_342(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $75, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1544(%rbp), %r10
    leaq -592(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1544(%rbp), %r10
    leaq -1584(%rbp), %r11
    leaq L_str_343(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1544(%rbp), %r10
    leaq -664(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1544(%rbp), %r10
    leaq -1600(%rbp), %r11
    leaq L_str_344(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1544(%rbp), %r10
    leaq -1056(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -1544(%rbp), %r10
    leaq -1616(%rbp), %r11
    leaq L_str_345(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1544(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1544(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f128_b1916
L_f128_b1914:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_346(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $23, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -592(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_347(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -664(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_348(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $9, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -1056(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_349(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $5, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -1264(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f128_b1915:
    movq -1376(%rbp), %r8
    testq %r8, %r8
    je L_f128_b1919
    jmp L_f128_b1918
L_f128_b1916:
    leaq -1544(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1917:
    jmp L_f128_b1915
L_f128_b1919:
    movq -1272(%rbp), %r8
    testq %r8, %r8
    jne L_f128_b1920
L_f128_b1921:
    movq -1136(%rbp), %r8
    testq %r8, %r8
    jne L_f128_b1922
L_f128_b1923:
L_f128_b1924:
    leaq -1056(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1925:
L_f128_b1926:
    leaq -880(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1927:
L_f128_b1928:
    leaq -808(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1929:
    testq %rbx, %rbx
    jne L_f128_b1930
L_f128_b1931:
L_f128_b1932:
    leaq -592(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1933:
L_f128_b1934:
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1935:
L_f128_b1936:
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1937:
    testq %r15, %r15
    jne L_f128_b1938
L_f128_b1939:
    testq %r14, %r14
    je L_f128_b1941
    jmp L_f128_b1940
L_f128_b1853:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1854
L_f128_b1855:
    leaq -336(%rbp), %rax
    movq %rax, -1840(%rbp)
    movq -248(%rbp), %r9
    leaq 11(%r9), %r10
    leaq -248(%rbp), %r8
    movq 8(%r8), %r9
    leaq -11(%r9), %r11
    movq -1840(%rbp), %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    testq %r15, %r15
    je L_f128_b1859
L_f128_b1858:
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1859
L_f128_b1867:
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1868
L_f128_b1869:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1870:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f128_b1871:
    leaq -688(%rbp), %r8
    leaq L_str_330(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $51, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -664(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -592(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    testq %r15, %r15
    je L_f128_b1883
L_f128_b1882:
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1883
L_f128_b1884:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1885:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f128_b1886:
    leaq -712(%rbp), %rbx
    leaq -728(%rbp), %r10
    leaq L_str_331(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -664(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -664(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, %rbx
    jmp L_f128_b1888
L_f128_b1891:
    leaq -664(%rbp), %r11
    movq %r11, %rdi
    call won_has_unsafe_toml_char
    movq %rax, %r8
    movq %r8, %r10
    jmp L_f128_b1892
L_f128_b1893:
    leaq -744(%rbp), %r8
    leaq L_str_332(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $57, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    testq %rbx, %rbx
    je L_f128_b1897
L_f128_b1896:
    leaq -664(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1897
L_f128_b1904:
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1905
L_f128_b1906:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1907:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f128_b1908:
    leaq -944(%rbp), %r12
    leaq -880(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -960(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -984(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -808(%rbp), %r10
    movq %r10, %rdi
    movl $10, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -808(%rbp), %r10
    movq -984(%rbp), %r11
    leaq -984(%rbp), %r8
    movq 8(%r8), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    jmp L_f128_b1911
L_f128_b1918:
    xorl %r8d, %r8d
    movq %r8, -1376(%rbp)
    leaq -1368(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1919
L_f128_b1920:
    xorl %r8d, %r8d
    movq %r8, -1272(%rbp)
    leaq -1264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1921
L_f128_b1922:
    xorl %r8d, %r8d
    movq %r8, -1136(%rbp)
    leaq -1128(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1923
L_f128_b1930:
    leaq -664(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1931
L_f128_b1938:
    leaq -184(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f128_b1939
L_f128_b1940:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f128_b1941:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_update
.p2align 4
won_cmd_update:
    pushq %rbp
    movq %rsp, %rbp
    subq $1248, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1240(%rbp)
L_f129_b10677:
    leaq -72(%rbp), %r12
    leaq -88(%rbp), %r8
    leaq L_str_350(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -704(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -728(%rbp), %r13
    movq -704(%rbp), %rax
    movq %rax, -1208(%rbp)
    leaq -704(%rbp), %r8
    movq 8(%r8), %r15
    leaq -768(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -792(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -792(%rbp), %r14
    movq %r14, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f129_b10682
L_f129_b10681:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f129_b10687
L_f129_b10682:
    testq %r15, %r15
    ja L_f129_b10684
L_f129_b10685:
L_f129_b10686:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f129_b10687:
    leaq -792(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r12, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1248(%rbp)
    movq -1240(%rbp), %rax
    movslq %eax, %rax
    movq %rax, %r9
    cmpq $3, %r9
    jl L_f129_b10740
    jmp L_f129_b10697
L_f129_b10701:
    leaq -904(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f129_b10726
L_f129_b10705:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f129_b10711
L_f129_b10706:
    testq %r15, %r15
    ja L_f129_b10708
L_f129_b10709:
L_f129_b10710:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f129_b10711:
    leaq -904(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f129_b10726:
    leaq -168(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1224(%rbp)
    leaq -168(%rbp), %r8
    leaq -192(%rbp), %r9
    leaq L_str_351(%rip), %r10
    movq %r10, %rcx
    movq %rcx, (%r9)
    leaq 8(%r9), %r11
    movl $2, %r10d
    movq %r10, %rcx
    movq %rcx, (%r11)
    leaq -1000(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -1000(%rbp), %r9
    movq 8(%r9), %r10
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jbe L_f129_b10729
L_f129_b10728:
    xorl %r9d, %r9d
    movq %r9, %r11
    jmp L_f129_b10739
L_f129_b10729:
    movq (%r8), %r14
    movq -1000(%rbp), %r15
    cmpq %r10, %r10
    je L_f129_b10733
L_f129_b10732:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f129_b10738
L_f129_b10733:
    testq %r10, %r10
    jne L_f129_b10736
L_f129_b10735:
    movl $1, %r8d
    movq %r8, %r9
L_f129_b10738:
    movq %r9, %r11
L_f129_b10739:
    testq %r11, %r11
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f129_b10762
    jmp L_f129_b10761
L_f129_b10740:
    movq -1248(%rbp), %r14
.p2align 5
L_f129_b10741:
    leaq -216(%rbp), %r15
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -232(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1056(%rbp), %r8
    movq %r8, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -1080(%rbp), %r13
    movq -1056(%rbp), %rax
    movq %rax, -1232(%rbp)
    leaq -1056(%rbp), %r8
    movq 8(%r8), %rbx
    leaq -1120(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1144(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1144(%rbp), %r12
    movq %r12, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f129_b10746
L_f129_b10745:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f129_b10751
L_f129_b10746:
    testq %rbx, %rbx
    ja L_f129_b10748
L_f129_b10749:
L_f129_b10750:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f129_b10751:
    leaq -1144(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r15, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -256(%rbp), %r8
    movq %r8, %rdi
    movq %r15, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -256(%rbp), %r10
    leaq -280(%rbp), %r11
    leaq L_str_352(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -296(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f129_b10769
    jmp L_f129_b10768
L_f129_b10761:
    leaq -168(%rbp), %rbx
    jmp L_f129_b10764
L_f129_b10762:
    movq -1248(%rbp), %r12
    movq -1224(%rbp), %r8
.p2align 5
L_f129_b10763:
    testq %r8, %r8
    je L_f129_b10767
    jmp L_f129_b10766
L_f129_b10764:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10765:
    leaq -112(%rbp), %r9
    xorl %r8d, %r8d
    movq %r9, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r12d
    jmp L_f129_b10763
L_f129_b10767:
    movq %r12, %r14
    jmp L_f129_b10741
L_f129_b10769:
L_f129_b10770:
    leaq -336(%rbp), %r12
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -352(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -376(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -408(%rbp), %r12
    leaq -376(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -424(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_crypto_sha256__sha256_str
    leaq -448(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -472(%rbp), %r10
    leaq L_str_354(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1240(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f129_b10776
    jmp L_f129_b10775
L_f129_b10771:
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10772:
    testq %r14, %r14
    je L_f129_b10774
    jmp L_f129_b10773
L_f129_b10775:
    leaq -496(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -520(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -520(%rbp), %r10
    leaq -544(%rbp), %r11
    leaq L_str_355(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $82, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -520(%rbp), %r10
    leaq -448(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -520(%rbp), %r10
    leaq -560(%rbp), %r11
    leaq L_str_356(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -520(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f129_b10778
L_f129_b10776:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_357(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $21, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_358(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $9, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -448(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_359(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f129_b10777:
    jmp L_f129_b10780
L_f129_b10778:
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10779:
    jmp L_f129_b10777
L_f129_b10780:
    leaq -448(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10781:
L_f129_b10782:
    leaq -376(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10783:
L_f129_b10784:
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10785:
    testq %r14, %r14
    je L_f129_b10787
    jmp L_f129_b10786
L_f129_b10684:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1208(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r15, %r8
    movq %r8, 8(%r14)
    jmp L_f129_b10686
L_f129_b10697:
    leaq -144(%rbp), %r13
    leaq -880(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -904(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movl $2, %r9d
    movslq %r8d, %r8
    cmpq %r8, %r9
    jge L_f129_b10701
L_f129_b10702:
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -1216(%rbp)
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r15
    leaq -904(%rbp), %r14
    movq %r14, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f129_b10706
    jmp L_f129_b10705
L_f129_b10708:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1216(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r15, %r8
    movq %r8, 8(%r14)
    jmp L_f129_b10710
L_f129_b10736:
    movq %r14, %rdi
    movq %r15, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r9
    jmp L_f129_b10738
L_f129_b10748:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1232(%rbp), %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %rbx, %r8
    movq %r8, 8(%r12)
    jmp L_f129_b10750
L_f129_b10766:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f129_b10767
L_f129_b10768:
    leaq -312(%rbp), %r8
    leaq L_str_353(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $49, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f129_b10771
L_f129_b10773:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10774:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f129_b10786:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f129_b10787:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_audit_caps
.p2align 4
won_cmd_audit_caps:
    pushq %rbp
    movq %rsp, %rbp
    subq $2384, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -2376(%rbp)
L_f130_b1973:
    leaq -72(%rbp), %r12
    leaq -88(%rbp), %r10
    leaq L_str_360(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -2384(%rbp)
    movl $2, %r8d
    movq -2376(%rbp), %rax
    movslq %eax, %rax
    movq %rax, %r13
    movq %r8, %r14
.p2align 5
L_f130_b1974:
    movslq %r14d, %rbx
    cmpq %r13, %rbx
    setl %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f130_b1974_else
    jmp L_f130_b1975
L_f130_b1974_else:
    movq -2384(%rbp), %r15
    jmp L_f130_b1976
L_f130_b1975:
    leaq -152(%rbp), %r12
    movq %r12, %rdi
    movq %r14, %rsi
    call won_arg_str
    leaq -176(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -184(%rbp)
    leaq -176(%rbp), %r10
    leaq -200(%rbp), %r11
    leaq L_str_361(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f130_b1978
    jmp L_f130_b1977
.p2align 5
L_f130_b1976:
    leaq -224(%rbp), %r12
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -240(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -264(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -272(%rbp)
    leaq -264(%rbp), %r10
    leaq -288(%rbp), %r11
    leaq L_str_362(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -312(%rbp), %r12
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -328(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -352(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -360(%rbp)
    leaq -352(%rbp), %r10
    leaq -376(%rbp), %r11
    leaq L_str_363(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -264(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -392(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f130_b1987
    jmp L_f130_b1986
L_f130_b1978:
    addq $1, %rbx
    movslq %ebx, %r12
    movq -184(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b1984
L_f130_b1985:
    movq %r12, %r14
    jmp L_f130_b1974
L_f130_b1986:
    leaq -408(%rbp), %r8
    leaq L_str_364(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $40, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -360(%rbp), %r8
    testq %r8, %r8
    je L_f130_b1990
    jmp L_f130_b1989
L_f130_b1987:
    leaq -432(%rbp), %r12
    leaq -264(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -448(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -472(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -480(%rbp)
    leaq -352(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -496(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    movq %r8, -504(%rbp)
    leaq -528(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -552(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -560(%rbp)
    testq %r8, %r8
    je L_f130_b1996
    jmp L_f130_b1995
L_f130_b1990:
    movq -272(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b1991
L_f130_b1992:
    testq %r15, %r15
    je L_f130_b1994
    jmp L_f130_b1993
L_f130_b1996:
.p2align 5
L_f130_b1997:
    xorl %r8d, %r8d
    movq %r8, -608(%rbp)
    xorl %r8d, %r8d
    movq %r8, -616(%rbp)
    xorl %r8d, %r8d
    movq %r8, -624(%rbp)
    xorl %r8d, %r8d
    movq %r8, -632(%rbp)
    xorl %r8d, %r8d
    movq %r8, -640(%rbp)
    jmp L_f130_b2000
L_f130_b1999:
    leaq -552(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -560(%rbp)
    jmp L_f130_b1997
.p2align 5
L_f130_b2000:
    movq -640(%rbp), %r8
    leaq -472(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f130_b2002
L_f130_b2001:
    movq -640(%rbp), %r8
    movq %r8, -648(%rbp)
    jmp L_f130_b2003
L_f130_b2002:
    xorl %r8d, %r8d
    movq %r8, -952(%rbp)
    xorl %r8d, %r8d
    movq %r8, -960(%rbp)
    xorl %r8d, %r8d
    movq %r8, -968(%rbp)
    movq -504(%rbp), %r8
    movq %r8, -976(%rbp)
    testq %r8, %r8
    je L_f130_b2058
    jmp L_f130_b2057
.p2align 5
L_f130_b2003:
    movq -648(%rbp), %r8
    leaq -472(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f130_b2005
L_f130_b2004:
    movq -472(%rbp), %r9
    movq -648(%rbp), %r8
    movzbq (%r9,%r8,1), %r8
    cmpq $10, %r8
    jne L_f130_b2007
    jmp L_f130_b2006
.p2align 5
L_f130_b2005:
    leaq -680(%rbp), %r12
    movq -472(%rbp), %r9
    movq -640(%rbp), %r8
    movq %r9, %r10
    addq %r8, %r10
    movq -648(%rbp), %r9
    movq %r9, %r11
    subq %r8, %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -704(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -712(%rbp)
    leaq -736(%rbp), %r12
    leaq -704(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -760(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -768(%rbp)
    leaq -760(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f130_b2010
    jmp L_f130_b2009
L_f130_b2006:
    jmp L_f130_b2005
L_f130_b2007:
    movq -648(%rbp), %r8
    addq $1, %r8
    movq %r8, -648(%rbp)
    jmp L_f130_b2003
L_f130_b2009:
    xorl %r8d, %r8d
    movq %r8, -776(%rbp)
    movq -760(%rbp), %r9
    movzbq (%r9), %r8
    movq %r8, -776(%rbp)
    movzbq %r8b, %r8
    cmpq $35, %r8
    jne L_f130_b2013
    jmp L_f130_b2012
L_f130_b2010:
.p2align 5
L_f130_b2011:
    movq -648(%rbp), %r8
    addq $1, %r8
    movq %r8, -640(%rbp)
    movq -768(%rbp), %r8
    testq %r8, %r8
    je L_f130_b2054
    jmp L_f130_b2053
L_f130_b2012:
    movq -648(%rbp), %r8
    addq $1, %r8
    movq %r8, -640(%rbp)
    movq -768(%rbp), %r8
    testq %r8, %r8
    je L_f130_b2016
    jmp L_f130_b2015
L_f130_b2013:
    movq -776(%rbp), %r8
    movzbq %r8b, %r8
    cmpq $91, %r8
    jne L_f130_b2020
    jmp L_f130_b2019
L_f130_b2016:
    movq -712(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2017
L_f130_b2018:
    jmp L_f130_b2000
L_f130_b2020:
    movq -632(%rbp), %r8
    xorl %r9d, %r9d
    testq %r8, %r8
    je L_f130_b2020_else
    jmp L_f130_b2022
L_f130_b2020_else:
    movq %r9, %rbx
    jmp L_f130_b2023
.p2align 5
L_f130_b2021:
    jmp L_f130_b2011
L_f130_b2023:
    testq %rbx, %rbx
    je L_f130_b2025
L_f130_b2024:
    xorl %r8d, %r8d
    movq %r8, -816(%rbp)
    jmp L_f130_b2027
L_f130_b2025:
.p2align 5
L_f130_b2026:
    jmp L_f130_b2021
.p2align 5
L_f130_b2027:
    movq -816(%rbp), %r8
    leaq -760(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f130_b2029
L_f130_b2028:
    xorl %r8d, %r8d
    movq %r8, -824(%rbp)
    movq -760(%rbp), %r9
    movq -816(%rbp), %r8
    movzbq (%r9,%r8,1), %r8
    movq %r8, -824(%rbp)
    movzbq %r8b, %r8
    cmpq $35, %r8
    jne L_f130_b2031
    jmp L_f130_b2030
.p2align 5
L_f130_b2029:
    jmp L_f130_b2026
L_f130_b2030:
    jmp L_f130_b2029
L_f130_b2031:
    movq -824(%rbp), %r8
    movzbq %r8b, %r8
    cmpq $34, %r8
    jne L_f130_b2034
L_f130_b2033:
    movq -816(%rbp), %r8
    addq $1, %r8
    movq %r8, -832(%rbp)
    jmp L_f130_b2036
L_f130_b2034:
    movq -816(%rbp), %r8
    addq $1, %r8
    movq %r8, -816(%rbp)
.p2align 5
L_f130_b2035:
    jmp L_f130_b2027
.p2align 5
L_f130_b2036:
    movq -832(%rbp), %r8
    leaq -760(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r8
    jae L_f130_b2038
L_f130_b2037:
    movq -760(%rbp), %r9
    movq -832(%rbp), %r8
    movzbq (%r9,%r8,1), %r8
    cmpq $34, %r8
    jne L_f130_b2040
    jmp L_f130_b2039
.p2align 5
L_f130_b2038:
    leaq -864(%rbp), %r12
    movq -760(%rbp), %r9
    movq -816(%rbp), %r8
    leaq 1(%r8), %r11
    movq %r9, %r10
    addq %r11, %r10
    movq -832(%rbp), %r9
    addq $1, %r8
    movq %r9, %r11
    subq %r8, %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -888(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -896(%rbp)
    leaq -888(%rbp), %r10
    leaq -912(%rbp), %r11
    leaq L_str_367(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f130_b2043
    jmp L_f130_b2042
L_f130_b2039:
    jmp L_f130_b2038
L_f130_b2040:
    movq -832(%rbp), %r8
    addq $1, %r8
    movq %r8, -832(%rbp)
    jmp L_f130_b2036
L_f130_b2042:
    movl $1, %r8d
    movq %r8, -608(%rbp)
.p2align 5
L_f130_b2044:
    movq -832(%rbp), %r8
    addq $1, %r8
    movq %r8, -816(%rbp)
    movq -896(%rbp), %r8
    testq %r8, %r8
    je L_f130_b2052
    jmp L_f130_b2051
L_f130_b2045:
    movl $1, %r8d
    movq %r8, -616(%rbp)
.p2align 5
L_f130_b2047:
    jmp L_f130_b2044
L_f130_b2048:
    movl $1, %r8d
    movq %r8, -624(%rbp)
    jmp L_f130_b2050
L_f130_b2049:
L_f130_b2050:
    jmp L_f130_b2047
L_f130_b2052:
    jmp L_f130_b2035
L_f130_b2054:
    movq -712(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2055
L_f130_b2056:
    jmp L_f130_b2000
L_f130_b2057:
    xorl %r8d, %r8d
    movq %r8, -984(%rbp)
    leaq -1008(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1032(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1040(%rbp)
    leaq -1064(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1088(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1096(%rbp)
    leaq -1120(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1144(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1152(%rbp)
    leaq -1176(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1200(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1208(%rbp)
    xorl %r8d, %r8d
    movq %r8, -1216(%rbp)
    jmp L_f130_b2060
L_f130_b2058:
.p2align 5
L_f130_b2059:
    movq -976(%rbp), %r9
    xorl %r10d, %r10d
    testq %r9, %r9
    je L_f130_b2059_else
    jmp L_f130_b2173
L_f130_b2059_else:
    movq %r10, %r8
    jmp L_f130_b2174
.p2align 5
L_f130_b2060:
    movq -1216(%rbp), %r9
    leaq -552(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    ja L_f130_b2062
L_f130_b2061:
    movq -1216(%rbp), %r9
    movq %r9, -1224(%rbp)
    leaq -552(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    setae %al
    movzbq %al, %r10
    movq %r10, -1232(%rbp)
    testq %r10, %r10
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f130_b2064
    jmp L_f130_b2063
.p2align 5
L_f130_b2062:
    movq -1208(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2166
    jmp L_f130_b2165
L_f130_b2063:
    jmp L_f130_b2066
L_f130_b2064:
.p2align 5
L_f130_b2065:
    leaq -1264(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -1288(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1296(%rbp)
    movq -1232(%rbp), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f130_b2073
    jmp L_f130_b2072
.p2align 5
L_f130_b2066:
    movq -1224(%rbp), %r9
    leaq -552(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    jae L_f130_b2068
L_f130_b2067:
    movq -552(%rbp), %r10
    movq -1224(%rbp), %r9
    movzbq (%r10,%r9,1), %r9
    cmpq $10, %r9
    jne L_f130_b2070
    jmp L_f130_b2069
.p2align 5
L_f130_b2068:
    jmp L_f130_b2065
L_f130_b2069:
    jmp L_f130_b2068
L_f130_b2070:
    movq -1224(%rbp), %r9
    addq $1, %r9
    movq %r9, -1224(%rbp)
    jmp L_f130_b2066
L_f130_b2073:
.p2align 5
L_f130_b2074:
    movq -1232(%rbp), %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r11
    xorl %r10d, %r10d
    testq %r11, %r11
    je L_f130_b2074_else
    jmp L_f130_b2079
L_f130_b2074_else:
    movq %r10, %r9
    jmp L_f130_b2080
L_f130_b2076:
    leaq -1288(%rbp), %r10
    movq %r10, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r10d
    movq %r10, -1296(%rbp)
    movq -1352(%rbp), %r10
    testq %r10, %r10
    jne L_f130_b2077
L_f130_b2078:
    jmp L_f130_b2074
L_f130_b2080:
    movq %r9, -1400(%rbp)
    movl $1, %r10d
    testq %r9, %r9
    je L_f130_b2081
    movq %r10, %r11
    jmp L_f130_b2082
L_f130_b2081:
    movq -1232(%rbp), %r9
    movq %r9, %r11
L_f130_b2082:
    xorl %r9d, %r9d
    testq %r11, %r11
    je L_f130_b2082_else
    jmp L_f130_b2083
L_f130_b2082_else:
    movq %r9, %r10
    jmp L_f130_b2084
L_f130_b2083:
    movq -984(%rbp), %r9
    movq %r9, %r10
L_f130_b2084:
    testq %r10, %r10
    je L_f130_b2086
L_f130_b2085:
    leaq -1032(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r11
    movl $1, %r9d
    testq %r11, %r11
    je L_f130_b2088
    movq %r9, %rbx
    jmp L_f130_b2089
L_f130_b2086:
.p2align 5
L_f130_b2087:
    movq -1232(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2133
    jmp L_f130_b2132
L_f130_b2088:
    leaq -1088(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r11
    movq %r11, %rbx
L_f130_b2089:
    movl $1, %r9d
    testq %rbx, %rbx
    je L_f130_b2090
    movq %r9, %r10
    jmp L_f130_b2091
L_f130_b2090:
    leaq -1200(%rbp), %r9
    movq 8(%r9), %r11
    cmpq $64, %r11
    setne %al
    movzbq %al, %rdi
    movq %rdi, %r10
L_f130_b2091:
    testq %r10, %r10
    je L_f130_b2093
L_f130_b2092:
    xorl %r9d, %r9d
    movq %r9, -976(%rbp)
.p2align 5
L_f130_b2094:
    xorl %r9d, %r9d
    movq %r9, -1632(%rbp)
    jmp L_f130_b2102
L_f130_b2095:
    xorl %r9d, %r9d
    movq %r9, -976(%rbp)
    jmp L_f130_b2097
L_f130_b2096:
L_f130_b2097:
    movq -1608(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2098
L_f130_b2099:
    movq -1472(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2100
L_f130_b2101:
    jmp L_f130_b2094
.p2align 5
L_f130_b2102:
    movq -1632(%rbp), %r9
    leaq -1144(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    jae L_f130_b2104
L_f130_b2103:
    movq -1632(%rbp), %r9
    movq %r9, -1640(%rbp)
    jmp L_f130_b2105
L_f130_b2104:
    leaq -1832(%rbp), %r12
    movq $0, (%r12)
    leaq 8(%r12), %r10
    movq $0, (%r10)
    leaq 16(%r12), %r10
    movq $0, (%r10)
    movq -1040(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2125
    jmp L_f130_b2124
.p2align 5
L_f130_b2105:
    movq -1640(%rbp), %r9
    leaq -1144(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    jae L_f130_b2107
L_f130_b2106:
    movq -1144(%rbp), %r10
    movq -1640(%rbp), %r9
    movzbq (%r10,%r9,1), %r9
    cmpq $44, %r9
    jne L_f130_b2109
    jmp L_f130_b2108
.p2align 5
L_f130_b2107:
    leaq -1672(%rbp), %r13
    movq -1144(%rbp), %r10
    movq -1632(%rbp), %r9
    addq %r9, %r10
    movq -1640(%rbp), %r11
    subq %r9, %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -1696(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1704(%rbp)
    leaq -1728(%rbp), %r13
    leaq -1696(%rbp), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -1752(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1760(%rbp)
    leaq -1752(%rbp), %r10
    leaq -1776(%rbp), %r11
    leaq L_str_373(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $3, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r9
    testq %r9, %r9
    je L_f130_b2112
    jmp L_f130_b2111
L_f130_b2108:
    jmp L_f130_b2107
L_f130_b2109:
    movq -1640(%rbp), %r9
    addq $1, %r9
    movq %r9, -1640(%rbp)
    jmp L_f130_b2105
L_f130_b2111:
    movl $1, %r9d
    movq %r9, -952(%rbp)
.p2align 5
L_f130_b2113:
    movq -1640(%rbp), %r9
    addq $1, %r9
    movq %r9, -1632(%rbp)
    movq -1760(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2121
    jmp L_f130_b2120
L_f130_b2114:
    movl $1, %r9d
    movq %r9, -960(%rbp)
.p2align 5
L_f130_b2116:
    jmp L_f130_b2113
L_f130_b2117:
    movl $1, %r9d
    movq %r9, -968(%rbp)
    jmp L_f130_b2119
L_f130_b2118:
L_f130_b2119:
    jmp L_f130_b2116
L_f130_b2121:
    movq -1704(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2122
L_f130_b2123:
    jmp L_f130_b2102
L_f130_b2125:
    leaq -1032(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1040(%rbp)
    leaq -1856(%rbp), %r12
    movq $0, (%r12)
    leaq 8(%r12), %r10
    movq $0, (%r10)
    leaq 16(%r12), %r10
    movq $0, (%r10)
    movq -1096(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2126
L_f130_b2127:
    leaq -1088(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1096(%rbp)
    leaq -1880(%rbp), %r12
    movq $0, (%r12)
    leaq 8(%r12), %r10
    movq $0, (%r10)
    leaq 16(%r12), %r10
    movq $0, (%r10)
    movq -1152(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2128
L_f130_b2129:
    leaq -1144(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1152(%rbp)
    leaq -1904(%rbp), %r12
    movq $0, (%r12)
    leaq 8(%r12), %r10
    movq $0, (%r10)
    leaq 16(%r12), %r10
    movq $0, (%r10)
    movq -1208(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2130
L_f130_b2131:
    leaq -1200(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1208(%rbp)
    xorl %r9d, %r9d
    movq %r9, -984(%rbp)
    jmp L_f130_b2087
L_f130_b2132:
    movq -1296(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2136
    jmp L_f130_b2135
L_f130_b2133:
    movq -1400(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2138
    jmp L_f130_b2137
L_f130_b2136:
    jmp L_f130_b2062
L_f130_b2137:
    movl $1, %r9d
    movq %r9, -984(%rbp)
    jmp L_f130_b2139
L_f130_b2138:
    movq -984(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2141
    jmp L_f130_b2140
.p2align 5
L_f130_b2139:
    movq -1224(%rbp), %r9
    addq $1, %r9
    movq %r9, -1216(%rbp)
    movq -1296(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2164
    jmp L_f130_b2163
L_f130_b2141:
.p2align 5
L_f130_b2142:
    jmp L_f130_b2139
L_f130_b2143:
    leaq -1944(%rbp), %rbx
    leaq -1288(%rbp), %r10
    leaq -1960(%rbp), %r11
    leaq L_str_377(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $4, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_toml_extract_quoted
    movq -1040(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2147
    jmp L_f130_b2146
L_f130_b2144:
    leaq -1288(%rbp), %r10
    leaq -1976(%rbp), %r11
    leaq L_str_378(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $11, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r9
    testq %r9, %r9
    je L_f130_b2149
    jmp L_f130_b2148
.p2align 5
L_f130_b2145:
    jmp L_f130_b2142
L_f130_b2147:
    leaq -1032(%rbp), %r9
    movq %r9, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1040(%rbp)
    jmp L_f130_b2145
L_f130_b2148:
    leaq -2000(%rbp), %r12
    leaq -1288(%rbp), %r10
    leaq -2016(%rbp), %r11
    leaq L_str_379(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_toml_extract_quoted
    movq -1096(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2152
    jmp L_f130_b2151
L_f130_b2149:
    leaq -1288(%rbp), %r10
    leaq -2032(%rbp), %r11
    leaq L_str_380(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $16, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r9
    testq %r9, %r9
    je L_f130_b2154
    jmp L_f130_b2153
.p2align 5
L_f130_b2150:
    jmp L_f130_b2145
L_f130_b2152:
    leaq -1088(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1096(%rbp)
    jmp L_f130_b2150
L_f130_b2153:
    leaq -2056(%rbp), %r13
    leaq -1288(%rbp), %r10
    leaq -2072(%rbp), %r11
    leaq L_str_381(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $12, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_toml_extract_quoted
    movq -1152(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2157
    jmp L_f130_b2156
L_f130_b2154:
    leaq -1288(%rbp), %r10
    leaq -2088(%rbp), %r11
    leaq L_str_382(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $20, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r9
    testq %r9, %r9
    je L_f130_b2159
    jmp L_f130_b2158
.p2align 5
L_f130_b2155:
    jmp L_f130_b2150
L_f130_b2157:
    leaq -1144(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1152(%rbp)
    jmp L_f130_b2155
L_f130_b2159:
.p2align 5
L_f130_b2160:
    jmp L_f130_b2155
L_f130_b2162:
    leaq -1200(%rbp), %r9
    movq %r9, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1208(%rbp)
    jmp L_f130_b2160
L_f130_b2164:
    jmp L_f130_b2060
L_f130_b2166:
    movq -1152(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2167
L_f130_b2168:
    movq -1096(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2169
L_f130_b2170:
    movq -1040(%rbp), %r9
    testq %r9, %r9
    jne L_f130_b2171
L_f130_b2172:
    jmp L_f130_b2059
L_f130_b2173:
    movq -952(%rbp), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    movl $1, %r9d
    testq %r10, %r10
    je L_f130_b2175
    movq %r9, %r8
    jmp L_f130_b2176
.p2align 5
L_f130_b2174:
    xorl %r10d, %r10d
    testq %r8, %r8
    je L_f130_b2174_else
    jmp L_f130_b2177
L_f130_b2174_else:
    movq %r10, %r9
    jmp L_f130_b2178
L_f130_b2175:
    movq -608(%rbp), %r10
    movq %r10, %r8
L_f130_b2176:
    jmp L_f130_b2174
L_f130_b2177:
    movq -960(%rbp), %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    movl $1, %r8d
    testq %r10, %r10
    je L_f130_b2179
    movq %r8, %r9
    jmp L_f130_b2180
.p2align 5
L_f130_b2178:
    xorl %r8d, %r8d
    testq %r9, %r9
    je L_f130_b2178_else
    jmp L_f130_b2181
L_f130_b2178_else:
    movq %r8, %rbx
    jmp L_f130_b2182
L_f130_b2179:
    movq -616(%rbp), %r8
    movq %r8, %r9
L_f130_b2180:
    jmp L_f130_b2178
L_f130_b2181:
    movq -968(%rbp), %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f130_b2183
    movq %r8, %rbx
    jmp L_f130_b2184
.p2align 5
L_f130_b2182:
    movq %rbx, -2136(%rbp)
    leaq -2152(%rbp), %r10
    leaq L_str_384(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -2376(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f130_b2186
    jmp L_f130_b2185
L_f130_b2183:
    movq -624(%rbp), %r8
    movq %r8, %rbx
L_f130_b2184:
    jmp L_f130_b2182
L_f130_b2185:
    leaq -2176(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -2200(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -2208(%rbp)
    leaq -2200(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -2200(%rbp), %r10
    leaq -2224(%rbp), %r11
    leaq L_str_385(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $63, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    movq -2136(%rbp), %r8
    testq %r8, %r8
    je L_f130_b2189
    jmp L_f130_b2188
L_f130_b2186:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_391(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $25, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq -504(%rbp), %r8
    movq %r8, %r10
    andq $1, %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    leaq L_str_392(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $11, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq -976(%rbp), %r8
    movq %r8, %r10
    andq $1, %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    leaq L_str_393(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $11, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq -2136(%rbp), %r8
    movq %r8, %r10
    andq $1, %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f130_b2187:
    movq -2136(%rbp), %r8
    testq %r8, %r8
    je L_f130_b2194
    jmp L_f130_b2193
L_f130_b2188:
    leaq -2200(%rbp), %r10
    leaq -2240(%rbp), %r11
    leaq L_str_386(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f130_b2190
L_f130_b2189:
    leaq -2200(%rbp), %r10
    leaq -2256(%rbp), %r11
    leaq L_str_387(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
L_f130_b2190:
    leaq -2200(%rbp), %r10
    leaq -2272(%rbp), %r11
    leaq L_str_388(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2200(%rbp), %r10
    movq -504(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -2200(%rbp), %r10
    leaq -2288(%rbp), %r11
    leaq L_str_389(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $16, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2200(%rbp), %r10
    movq -976(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -2200(%rbp), %r10
    leaq -2304(%rbp), %r11
    leaq L_str_390(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -2200(%rbp), %r10
    movq -2136(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -2200(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -2200(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -2208(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2191
L_f130_b2192:
    jmp L_f130_b2187
L_f130_b2193:
    movq -560(%rbp), %r8
    testq %r8, %r8
    je L_f130_b2197
    jmp L_f130_b2196
L_f130_b2194:
    movq -560(%rbp), %r8
    testq %r8, %r8
    je L_f130_b2207
    jmp L_f130_b2206
L_f130_b2197:
    movq -480(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2198
L_f130_b2199:
    movq -360(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2200
L_f130_b2201:
    movq -272(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2202
L_f130_b2203:
    testq %r15, %r15
    je L_f130_b2205
    jmp L_f130_b2204
L_f130_b2207:
    movq -480(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2208
L_f130_b2209:
    movq -360(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2210
L_f130_b2211:
    movq -272(%rbp), %r8
    testq %r8, %r8
    jne L_f130_b2212
L_f130_b2213:
    testq %r15, %r15
    je L_f130_b2215
    jmp L_f130_b2214
L_f130_b1977:
    leaq -176(%rbp), %r12
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -112(%rbp), %r8
    xorl %r9d, %r9d
    movq %r9, -184(%rbp)
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r15d
    jmp L_f130_b1976
L_f130_b1984:
    xorl %r8d, %r8d
    movq %r8, -184(%rbp)
    leaq -176(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b1985
L_f130_b1989:
    xorl %r8d, %r8d
    movq %r8, -360(%rbp)
    leaq -352(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b1990
L_f130_b1991:
    xorl %r8d, %r8d
    movq %r8, -272(%rbp)
    leaq -264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b1992
L_f130_b1993:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f130_b1994:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f130_b1995:
    leaq -584(%rbp), %rbx
    leaq -352(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -600(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    movq -560(%rbp), %r8
    testq %r8, %r8
    je L_f130_b1999
L_f130_b1998:
    xorl %r8d, %r8d
    movq %r8, -560(%rbp)
    leaq -552(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b1999
L_f130_b2015:
    xorl %r8d, %r8d
    movq %r8, -768(%rbp)
    leaq -760(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2016
L_f130_b2017:
    xorl %r8d, %r8d
    movq %r8, -712(%rbp)
    leaq -704(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2018
L_f130_b2019:
    leaq -760(%rbp), %r10
    leaq -792(%rbp), %r11
    leaq L_str_365(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    movq %r8, -632(%rbp)
    jmp L_f130_b2021
L_f130_b2022:
    leaq -760(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_366(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    movq %r8, %rbx
    jmp L_f130_b2023
L_f130_b2043:
    leaq -888(%rbp), %r10
    leaq -928(%rbp), %r11
    leaq L_str_368(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    jne L_f130_b2045
L_f130_b2046:
    leaq -888(%rbp), %r10
    leaq -944(%rbp), %r11
    leaq L_str_369(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f130_b2049
    jmp L_f130_b2048
L_f130_b2051:
    xorl %r8d, %r8d
    movq %r8, -896(%rbp)
    leaq -888(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2052
L_f130_b2053:
    xorl %r8d, %r8d
    movq %r8, -768(%rbp)
    leaq -760(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2054
L_f130_b2055:
    xorl %r8d, %r8d
    movq %r8, -712(%rbp)
    leaq -704(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2056
L_f130_b2072:
    leaq -1320(%rbp), %rbx
    movq -552(%rbp), %r10
    movq -1216(%rbp), %r9
    addq %r9, %r10
    movq -1224(%rbp), %r11
    subq %r9, %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -1344(%rbp), %r9
    movq %r9, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1352(%rbp)
    leaq -1376(%rbp), %rbx
    leaq -1344(%rbp), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    movq -1296(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2076
L_f130_b2075:
    xorl %r10d, %r10d
    movq %r10, -1296(%rbp)
    leaq -1288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2076
L_f130_b2077:
    xorl %r10d, %r10d
    movq %r10, -1352(%rbp)
    leaq -1344(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2078
L_f130_b2079:
    leaq -1288(%rbp), %r10
    leaq -1392(%rbp), %r11
    leaq L_str_370(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $11, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %rdi
    movq %rdi, %r9
    jmp L_f130_b2080
L_f130_b2093:
    leaq -1424(%rbp), %r12
    leaq -1032(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r9
    leaq -1440(%rbp), %r11
    movq %r10, (%r11)
    movq %r9, 8(%r11)
    movq %r12, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1464(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1472(%rbp)
    leaq -1464(%rbp), %r10
    leaq -1488(%rbp), %r11
    leaq L_str_371(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -1464(%rbp), %r10
    leaq -1088(%rbp), %r9
    leaq 8(%r9), %rdi
    movq (%r9), %r11
    movq (%rdi), %r9
    leaq -1504(%rbp), %r12
    movq %r11, (%r12)
    movq %r9, 8(%r12)
    movq %r10, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -1464(%rbp), %r10
    leaq -1520(%rbp), %r11
    leaq L_str_372(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -1464(%rbp), %r10
    leaq -1144(%rbp), %r9
    leaq 8(%r9), %rdi
    movq (%r9), %r11
    movq (%rdi), %r9
    leaq -1536(%rbp), %r12
    movq %r11, (%r12)
    movq %r9, 8(%r12)
    movq %r10, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -1560(%rbp), %r12
    leaq -1464(%rbp), %r9
    leaq 8(%r9), %r11
    movq (%r9), %r10
    movq (%r11), %r9
    leaq -1576(%rbp), %r11
    movq %r10, (%r11)
    movq %r9, 8(%r11)
    movq %r12, %rdi
    movq %r11, %rsi
    call won___won_mod_std_crypto_sha256__sha256_str
    leaq -1600(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1608(%rbp)
    leaq -1200(%rbp), %r10
    leaq -1600(%rbp), %r9
    leaq 8(%r9), %rdi
    movq (%r9), %r11
    movq (%rdi), %r9
    leaq -1624(%rbp), %r12
    movq %r11, (%r12)
    movq %r9, 8(%r12)
    movq %r10, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f130_b2096
    jmp L_f130_b2095
L_f130_b2098:
    xorl %r9d, %r9d
    movq %r9, -1608(%rbp)
    leaq -1600(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2099
L_f130_b2100:
    xorl %r9d, %r9d
    movq %r9, -1472(%rbp)
    leaq -1464(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2101
L_f130_b2112:
    leaq -1752(%rbp), %r10
    leaq -1792(%rbp), %r11
    leaq L_str_374(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $4, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r9
    testq %r9, %r9
    jne L_f130_b2114
L_f130_b2115:
    leaq -1752(%rbp), %r10
    leaq -1808(%rbp), %r11
    leaq L_str_375(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $8, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r9
    testq %r9, %r9
    je L_f130_b2118
    jmp L_f130_b2117
L_f130_b2120:
    xorl %r9d, %r9d
    movq %r9, -1760(%rbp)
    leaq -1752(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2121
L_f130_b2122:
    xorl %r9d, %r9d
    movq %r9, -1704(%rbp)
    leaq -1696(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2123
L_f130_b2124:
    xorl %r9d, %r9d
    movq %r9, -1040(%rbp)
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2125
L_f130_b2126:
    xorl %r9d, %r9d
    movq %r9, -1096(%rbp)
    leaq -1088(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2127
L_f130_b2128:
    xorl %r9d, %r9d
    movq %r9, -1152(%rbp)
    leaq -1144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2129
L_f130_b2130:
    xorl %r9d, %r9d
    movq %r9, -1208(%rbp)
    leaq -1200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2131
L_f130_b2135:
    xorl %r9d, %r9d
    movq %r9, -1296(%rbp)
    leaq -1288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2136
L_f130_b2140:
    leaq -1288(%rbp), %r10
    leaq -1920(%rbp), %r11
    leaq L_str_376(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $8, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r9
    testq %r9, %r9
    je L_f130_b2144
    jmp L_f130_b2143
L_f130_b2146:
    xorl %r9d, %r9d
    movq %r9, -1040(%rbp)
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2147
L_f130_b2151:
    xorl %r9d, %r9d
    movq %r9, -1096(%rbp)
    leaq -1088(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2152
L_f130_b2156:
    xorl %r9d, %r9d
    movq %r9, -1152(%rbp)
    leaq -1144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2157
L_f130_b2158:
    leaq -2112(%rbp), %r14
    leaq -1288(%rbp), %r10
    leaq -2128(%rbp), %r11
    leaq L_str_383(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $16, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r14, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_toml_extract_quoted
    movq -1208(%rbp), %r9
    testq %r9, %r9
    je L_f130_b2162
L_f130_b2161:
    xorl %r9d, %r9d
    movq %r9, -1208(%rbp)
    leaq -1200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2162
L_f130_b2163:
    xorl %r9d, %r9d
    movq %r9, -1296(%rbp)
    leaq -1288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2164
L_f130_b2165:
    xorl %r9d, %r9d
    movq %r9, -1208(%rbp)
    leaq -1200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2166
L_f130_b2167:
    xorl %r9d, %r9d
    movq %r9, -1152(%rbp)
    leaq -1144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2168
L_f130_b2169:
    xorl %r9d, %r9d
    movq %r9, -1096(%rbp)
    leaq -1088(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2170
L_f130_b2171:
    xorl %r9d, %r9d
    movq %r9, -1040(%rbp)
    leaq -1032(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2172
L_f130_b2191:
    xorl %r8d, %r8d
    movq %r8, -2208(%rbp)
    leaq -2200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2192
L_f130_b2196:
    xorl %r8d, %r8d
    movq %r8, -560(%rbp)
    leaq -552(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2197
L_f130_b2198:
    xorl %r8d, %r8d
    movq %r8, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2199
L_f130_b2200:
    xorl %r8d, %r8d
    movq %r8, -360(%rbp)
    leaq -352(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2201
L_f130_b2202:
    xorl %r8d, %r8d
    movq %r8, -272(%rbp)
    leaq -264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2203
L_f130_b2204:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f130_b2205:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f130_b2206:
    xorl %r8d, %r8d
    movq %r8, -560(%rbp)
    leaq -552(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2207
L_f130_b2208:
    xorl %r8d, %r8d
    movq %r8, -480(%rbp)
    leaq -472(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2209
L_f130_b2210:
    xorl %r8d, %r8d
    movq %r8, -360(%rbp)
    leaq -352(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2211
L_f130_b2212:
    xorl %r8d, %r8d
    movq %r8, -272(%rbp)
    leaq -264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f130_b2213
L_f130_b2214:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f130_b2215:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_audit_deps
.p2align 4
won_cmd_audit_deps:
    pushq %rbp
    movq %rsp, %rbp
    subq $1248, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1184(%rbp)
L_f131_b10959:
    leaq -72(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -96(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1200(%rbp)
    movl $2, %r8d
    movq -1184(%rbp), %rax
    movslq %eax, %rax
    movq %rax, -1208(%rbp)
    movq %r8, %r14
.p2align 5
L_f131_b10960:
    movslq %r14d, %r15
    cmpq -1208(%rbp), %r15
    setl %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f131_b10960_else
    jmp L_f131_b10961
L_f131_b10960_else:
    movq -1200(%rbp), %rax
    movq %rax, -1216(%rbp)
    jmp L_f131_b11004
L_f131_b10961:
    leaq -136(%rbp), %r12
    leaq -1000(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -1024(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r15, %r15
    setl %al
    movzbq %al, %r10
    movl $1, %r9d
    testq %r10, %r10
    je L_f131_b10963
    movq %r9, %r11
L_f131_b10964:
    testq %r11, %r11
    je L_f131_b10966
L_f131_b10965:
    leaq -1024(%rbp), %r9
    movq %r12, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f131_b10990
L_f131_b10969:
    xorl %r9d, %r9d
    movq %r9, %r10
    jmp L_f131_b10975
L_f131_b10970:
    testq %rbx, %rbx
    ja L_f131_b10972
L_f131_b10973:
L_f131_b10974:
    movq (%r13), %r9
    movq 8(%r13), %r11
    movb $0, (%r9,%r11,1)
    movl $1, %r9d
    movq %r9, %r10
L_f131_b10975:
    leaq -1024(%rbp), %r9
    movq %r12, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f131_b10990:
    leaq -160(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -160(%rbp), %r9
    leaq -184(%rbp), %r10
    leaq L_str_394(%rip), %r11
    movq %r11, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %rdi
    movl $2, %r11d
    movq %r11, %rcx
    movq %rcx, (%rdi)
    leaq -1120(%rbp), %r11
    movq %r11, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -1120(%rbp), %r10
    movq 8(%r10), %r11
    movq 8(%r9), %r10
    cmpq %r10, %r11
    jbe L_f131_b10993
L_f131_b10992:
    xorl %r10d, %r10d
    movq %r10, %rdi
    jmp L_f131_b11003
L_f131_b10993:
    movq (%r9), %r10
    movq -1120(%rbp), %rbx
    cmpq %r11, %r11
    je L_f131_b10997
L_f131_b10996:
    xorl %r9d, %r9d
    movq %r9, %rsi
    jmp L_f131_b11002
L_f131_b10997:
    testq %r11, %r11
    jne L_f131_b11000
L_f131_b10999:
    movl $1, %r9d
    movq %r9, %rsi
L_f131_b11002:
    movq %rsi, %rdi
L_f131_b11003:
    testq %rdi, %rdi
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f131_b11006
    jmp L_f131_b11005
.p2align 5
L_f131_b11004:
    leaq -96(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r11
    movl $1, %r9d
    testq %r11, %r11
    je L_f131_b11019
    movq %r9, %r8
    jmp L_f131_b11020
L_f131_b11005:
    leaq -160(%rbp), %rax
    movq %rax, -1176(%rbp)
    leaq -96(%rbp), %rax
    movq %rax, -1192(%rbp)
    movq -1192(%rbp), %rax
    movq 16(%rax), %r9
    testq %r9, %r9
    ja L_f131_b11010
L_f131_b11011:
L_f131_b11012:
    leaq -96(%rbp), %r9
    movq %r9, %rdi
    movq -1176(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -1216(%rbp)
    jmp L_f131_b11004
L_f131_b11020:
    movl $1, %r9d
    testq %r8, %r8
    je L_f131_b11021
    movq %r9, %r10
L_f131_b11022:
    testq %r10, %r10
    je L_f131_b11024
L_f131_b11023:
    leaq -216(%rbp), %r8
    leaq L_str_395(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $54, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -1216(%rbp), %rax
    testq %rax, %rax
    je L_f131_b11027
    jmp L_f131_b11026
L_f131_b11024:
    leaq -240(%rbp), %r12
    leaq -256(%rbp), %r10
    leaq L_str_396(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -280(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r12d
    leaq -312(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -336(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -336(%rbp), %r10
    leaq -360(%rbp), %r11
    leaq L_str_397(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -336(%rbp), %r10
    leaq -96(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -392(%rbp), %r13
    leaq -408(%rbp), %r10
    leaq L_str_398(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -336(%rbp), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -440(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -440(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    setne %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f131_b11024_else
    jmp L_f131_b11028
L_f131_b11024_else:
    movq %r8, %r9
    jmp L_f131_b11029
L_f131_b11028:
    leaq -440(%rbp), %r8
    movq 8(%r8), %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r11
    movq %r11, %r9
L_f131_b11029:
    testq %r9, %r9
    jne L_f131_b11030
L_f131_b11031:
    movq %r12, %r13
L_f131_b11032:
    xorl %r8d, %r8d
    xorl %r9d, %r9d
    movq %r8, %rbx
    movq %r9, %r12
.p2align 5
L_f131_b11037:
    leaq -440(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r12
    jae L_f131_b11039
L_f131_b11038:
    movq -440(%rbp), %r9
    movzbq (%r9,%r12,1), %r8
    cmpq $10, %r8
    jne L_f131_b11041
L_f131_b11040:
    leaq 1(%rbx), %r9
    movq %r9, %rbx
    jmp L_f131_b11042
L_f131_b11041:
L_f131_b11042:
    addq $1, %r12
    jmp L_f131_b11037
L_f131_b11043:
    leaq -440(%rbp), %r10
    leaq -656(%rbp), %r11
    leaq L_str_403(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $17, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_contains
    movq %rax, %r8
    movq %r8, %r14
L_f131_b11044:
    leaq -96(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -680(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__file_size
    movq %rax, %r12
    leaq -704(%rbp), %r10
    leaq L_str_404(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1184(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f131_b11046
L_f131_b11045:
    leaq -728(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -752(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -752(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -752(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_405(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $77, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -752(%rbp), %r10
    leaq -96(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -752(%rbp), %r10
    leaq -792(%rbp), %r11
    leaq L_str_406(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $17, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -752(%rbp), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -752(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_407(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -752(%rbp), %r10
    leaq -280(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -752(%rbp), %r10
    leaq -824(%rbp), %r11
    leaq L_str_408(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -752(%rbp), %r10
    movq %r10, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_push_bool
    movq %rax, %r8
    leaq -752(%rbp), %r10
    leaq -840(%rbp), %r11
    leaq L_str_409(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -752(%rbp), %r10
    movq %r10, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -752(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    movq -752(%rbp), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    leaq -752(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f131_b11047
L_f131_b11046:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r15
    leaq L_str_410(%rip), %r10
    movq %r15, %rdi
    movq %r10, %rsi
    movl $23, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -96(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %rax
    movq %rax, -1240(%rbp)
    movq %r15, %rdi
    movq %r11, %rsi
    movq -1240(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_411(%rip), %r10
    movq %r15, %rdi
    movq %r10, %rsi
    movl $7, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r15, %rdi
    movq %r12, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_i64
    leaq L_str_412(%rip), %r10
    movq %r15, %rdi
    movq %r10, %rsi
    movl $11, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -280(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %r15, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_413(%rip), %r10
    movq %r15, %rdi
    movq %r10, %rsi
    movl $8, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    andq $1, %r14
    movq %r15, %rdi
    movq %r14, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_bool
    leaq L_str_414(%rip), %r10
    movq %r15, %rdi
    movq %r10, %rsi
    movl $11, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r15, %rdi
    movq %rbx, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_i64
    movq %r15, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %rbx
    movq %r15, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %rbx, %rdi
    xorl %eax, %eax
    call puts
L_f131_b11047:
    leaq -336(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f131_b11051:
    testq %r13, %r13
    jne L_f131_b11052
L_f131_b11053:
    movq -1216(%rbp), %rax
    testq %rax, %rax
    je L_f131_b11055
    jmp L_f131_b11054
L_f131_b10963:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r9
    movslq %r9d, %r9
    cmpq %r9, %r15
    setge %al
    movzbq %al, %r10
    movq %r10, %r11
    jmp L_f131_b10964
L_f131_b10966:
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -1224(%rbp)
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %rbx
    leaq -1024(%rbp), %r13
    movq %r13, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f131_b10970
    jmp L_f131_b10969
L_f131_b10972:
    movq (%r13), %r9
    movq 8(%r13), %r11
    movq %r9, %rax
    addq %r11, %rax
    movq %rax, -1232(%rbp)
    movq -1232(%rbp), %rdi
    movq -1224(%rbp), %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r9
    movq 8(%r13), %r9
    addq %rbx, %r9
    movq %r9, 8(%r13)
    jmp L_f131_b10974
L_f131_b11000:
    movq %r10, %rdi
    movq %rbx, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movq %r11, %rsi
    jmp L_f131_b11002
L_f131_b11006:
    leaq 1(%r15), %r10
    movslq %r10d, %r14
    leaq -160(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f131_b10960
L_f131_b11010:
    movq -1192(%rbp), %rax
    movq (%rax), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r9
    movq -1192(%rbp), %rax
    movq $0, (%rax)
    movl $8, %r9d
    movq -1192(%rbp), %r10
    addq %r9, %r10
    movq $0, (%r10)
    movl $16, %r9d
    movq -1192(%rbp), %r10
    addq %r9, %r10
    movq $0, (%r10)
    jmp L_f131_b11012
L_f131_b11019:
    leaq -96(%rbp), %r10
    movq %r10, %rdi
    call won_has_leading_dash
    movq %rax, %r9
    movq %r9, %r8
    jmp L_f131_b11020
L_f131_b11021:
    leaq -96(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -200(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r11, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    movq %r9, %r10
    jmp L_f131_b11022
L_f131_b11026:
    leaq -96(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f131_b11027:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f131_b11030:
    leaq -464(%rbp), %rbx
    leaq -480(%rbp), %r10
    leaq L_str_399(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -280(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %ebx
    leaq -504(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -528(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -528(%rbp), %r10
    leaq -552(%rbp), %r11
    leaq L_str_400(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -528(%rbp), %r10
    leaq -96(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -584(%rbp), %r13
    leaq -600(%rbp), %r10
    leaq L_str_401(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    leaq -528(%rbp), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -440(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -528(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    movq %rbx, %r13
    jmp L_f131_b11032
L_f131_b11039:
    leaq -440(%rbp), %r10
    leaq -640(%rbp), %r11
    leaq L_str_402(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $24, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_contains
    movq %rax, %r8
    movl $1, %r9d
    testq %r8, %r8
    je L_f131_b11043
    movq %r9, %r14
    jmp L_f131_b11044
L_f131_b11052:
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f131_b11053
L_f131_b11054:
    leaq -96(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f131_b11055:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_profile
.p2align 4
won_cmd_profile:
    pushq %rbp
    movq %rsp, %rbp
    subq $1360, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1328(%rbp)
L_f132_b11217:
    leaq -72(%rbp), %r12
    leaq -88(%rbp), %r8
    leaq L_str_415(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $12, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -976(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -1000(%rbp), %r13
    movq -976(%rbp), %rax
    movq %rax, -1320(%rbp)
    leaq -976(%rbp), %r8
    movq 8(%r8), %r15
    leaq -1040(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1064(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1064(%rbp), %r14
    movq %r14, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f132_b11222
L_f132_b11221:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f132_b11227
L_f132_b11222:
    testq %r15, %r15
    ja L_f132_b11224
L_f132_b11225:
L_f132_b11226:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f132_b11227:
    leaq -1064(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r12, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1336(%rbp)
    movl $2, %r8d
    movq -1328(%rbp), %rax
    movslq %eax, %rax
    movq %rax, -1344(%rbp)
    movq %r8, %r14
.p2align 5
L_f132_b11237:
    movslq %r14d, %rbx
    cmpq -1344(%rbp), %rbx
    setl %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f132_b11237_else
    jmp L_f132_b11238
L_f132_b11237_else:
    movq -1336(%rbp), %rax
    movq %rax, -1352(%rbp)
    jmp L_f132_b11281
L_f132_b11238:
    leaq -152(%rbp), %r12
    leaq -1152(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1176(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %rbx, %rbx
    setl %al
    movzbq %al, %r9
    movl $1, %r8d
    testq %r9, %r9
    je L_f132_b11240
    movq %r8, %r10
L_f132_b11241:
    testq %r10, %r10
    je L_f132_b11243
L_f132_b11242:
    leaq -1176(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f132_b11267
L_f132_b11246:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f132_b11252
L_f132_b11247:
    testq %r15, %r15
    ja L_f132_b11249
L_f132_b11250:
L_f132_b11251:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f132_b11252:
    leaq -1176(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f132_b11267:
    leaq -176(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -176(%rbp), %r8
    leaq -200(%rbp), %r9
    leaq L_str_416(%rip), %r10
    movq %r10, %rcx
    movq %rcx, (%r9)
    leaq 8(%r9), %r11
    movl $2, %r10d
    movq %r10, %rcx
    movq %rcx, (%r11)
    leaq -1272(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -1272(%rbp), %r9
    movq 8(%r9), %r10
    movq 8(%r8), %r9
    cmpq %r9, %r10
    jbe L_f132_b11270
L_f132_b11269:
    xorl %r9d, %r9d
    movq %r9, %r11
    jmp L_f132_b11280
L_f132_b11270:
    movq (%r8), %r12
    movq -1272(%rbp), %r13
    cmpq %r10, %r10
    je L_f132_b11274
L_f132_b11273:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f132_b11279
L_f132_b11274:
    testq %r10, %r10
    jne L_f132_b11277
L_f132_b11276:
    movl $1, %r8d
    movq %r8, %r9
L_f132_b11279:
    movq %r9, %r11
L_f132_b11280:
    testq %r11, %r11
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f132_b11283
    jmp L_f132_b11282
.p2align 5
L_f132_b11281:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_has_leading_dash
    movq %rax, %r8
    testq %r8, %r8
    je L_f132_b11292
    jmp L_f132_b11291
L_f132_b11283:
    addq $1, %rbx
    movslq %ebx, %r12
L_f132_b11289:
    leaq -176(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11290:
    movq %r12, %r14
    jmp L_f132_b11237
L_f132_b11292:
L_f132_b11293:
    leaq -240(%rbp), %r12
    leaq -256(%rbp), %r10
    leaq L_str_418(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__temp_path
    leaq -280(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -312(%rbp), %r12
    movq %r12, %rdi
    call won_resolve_wonc
    leaq -336(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_time_monotonic_ns
    movq %rax, %r12
    leaq -376(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -400(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -400(%rbp), %r10
    leaq -424(%rbp), %r11
    leaq L_str_419(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -400(%rbp), %r10
    leaq -440(%rbp), %r11
    leaq L_str_420(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -400(%rbp), %r10
    leaq -456(%rbp), %r11
    leaq L_str_421(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -400(%rbp), %r10
    leaq -280(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -400(%rbp), %r10
    leaq -112(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -488(%rbp), %r13
    leaq -336(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -504(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -400(%rbp), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -536(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    xorl %eax, %eax
    call won_rt_time_monotonic_ns
    movq %rax, %r13
    leaq -536(%rbp), %r8
    movq 24(%r8), %r9
    testq %r9, %r9
    je L_f132_b11297
L_f132_b11296:
    leaq -536(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f132_b11300
    jmp L_f132_b11299
L_f132_b11297:
L_f132_b11298:
    leaq -280(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -560(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__file_size
    movq %rax, %rbx
    leaq -592(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -616(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_time_monotonic_ns
    movq %rax, %r14
    leaq -664(%rbp), %r15
    leaq -280(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -680(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -616(%rbp), %r11
    movq %r15, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -712(%rbp), %r8
    movq %r8, %rdi
    movq %r15, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    xorl %eax, %eax
    call won_rt_time_monotonic_ns
    movq %rax, %r15
    leaq -280(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -736(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__remove
    movq %rax, %r8
    subq %r12, %r13
    movl $1000000, %r8d
    movq %r13, %rax
    cqto
    idivq %r8
    movq %rax, %r9
    movq %r9, -752(%rbp)
    subq %r14, %r15
    movl $1000, %r8d
    movq %r15, %rax
    cqto
    idivq %r8
    movq %rax, %r9
    movq %r9, -760(%rbp)
    leaq -776(%rbp), %r10
    leaq L_str_422(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1328(%rbp), %rdi
    movq %r10, %rsi
    call won_has_flag
    movq %rax, %r8
    testq %r8, %r8
    je L_f132_b11311
    jmp L_f132_b11310
L_f132_b11300:
L_f132_b11301:
    leaq -536(%rbp), %r8
    movq 24(%r8), %r12
L_f132_b11302:
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11303:
L_f132_b11304:
    leaq -336(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11305:
L_f132_b11306:
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11307:
    movq -1352(%rbp), %rax
    testq %rax, %rax
    je L_f132_b11309
    jmp L_f132_b11308
L_f132_b11310:
    leaq -800(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -824(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -824(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -824(%rbp), %r10
    leaq -848(%rbp), %r11
    leaq L_str_423(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $77, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -824(%rbp), %r10
    movq -752(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -824(%rbp), %r10
    leaq -864(%rbp), %r11
    leaq L_str_424(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -824(%rbp), %r10
    movq -760(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -824(%rbp), %r10
    leaq -880(%rbp), %r11
    leaq L_str_425(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $16, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -824(%rbp), %r10
    movq %r10, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -824(%rbp), %r10
    leaq -896(%rbp), %r11
    leaq L_str_426(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -824(%rbp), %r10
    leaq -712(%rbp), %r8
    movq 24(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -824(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -824(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f132_b11313
L_f132_b11311:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_427(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $24, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq -752(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_i64
    leaq L_str_428(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $8, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq -760(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_i64
    leaq L_str_429(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $14, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    movq %rbx, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_i64
    leaq L_str_430(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $6, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -712(%rbp), %r8
    movq 24(%r8), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    xorl %eax, %eax
    call won_rt_fstr_push_i64
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %rbx
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %rbx, %rdi
    xorl %eax, %eax
    call puts
.p2align 5
L_f132_b11312:
    leaq -712(%rbp), %r8
    movq 24(%r8), %rbx
    jmp L_f132_b11315
L_f132_b11313:
    leaq -824(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11314:
    jmp L_f132_b11312
L_f132_b11315:
    leaq -616(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11316:
L_f132_b11317:
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11318:
L_f132_b11319:
    leaq -336(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11320:
L_f132_b11321:
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11322:
    movq -1352(%rbp), %rax
    testq %rax, %rax
    je L_f132_b11324
    jmp L_f132_b11323
L_f132_b11224:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1320(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r15, %r8
    movq %r8, 8(%r14)
    jmp L_f132_b11226
L_f132_b11240:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movslq %r8d, %r8
    cmpq %r8, %rbx
    setge %al
    movzbq %al, %r9
    movq %r9, %r10
    jmp L_f132_b11241
L_f132_b11243:
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, -1360(%rbp)
    movq %r14, %rdi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r15
    leaq -1176(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f132_b11247
    jmp L_f132_b11246
L_f132_b11249:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1360(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f132_b11251
L_f132_b11277:
    movq %r12, %rdi
    movq %r13, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r9
    jmp L_f132_b11279
L_f132_b11282:
    leaq -176(%rbp), %r12
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1352(%rbp)
    jmp L_f132_b11281
L_f132_b11291:
    leaq -216(%rbp), %r8
    leaq L_str_417(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $38, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -1352(%rbp), %rax
    testq %rax, %rax
    je L_f132_b11295
L_f132_b11294:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11295:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f132_b11299:
    movq -536(%rbp), %r10
    leaq -536(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_write_stdout
    movq %rax, %r8
    jmp L_f132_b11301
L_f132_b11308:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11309:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f132_b11323:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f132_b11324:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_rpc
.p2align 4
won_cmd_rpc:
    pushq %rbp
    movq %rsp, %rbp
    subq $2064, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
L_f133_b11417:
    leaq -64(%rbp), %rbx
    movq %rbx, %rdi
    call won_resolve_wonc
    leaq -88(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
.p2align 5
L_f133_b11418:
    leaq -120(%rbp), %r13
    leaq -1888(%rbp), %r8
    movq $0, (%r8)
    leaq -1888(%rbp), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_read_stdin_line
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r9
    leaq -1928(%rbp), %r10
    movq %r8, (%r10)
    movq -1888(%rbp), %r11
    movq %r11, 8(%r10)
    movq %r9, %rcx
    movb %cl, 16(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -144(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -144(%rbp), %r8
    movzbq 16(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f133_b11424
    jmp L_f133_b11423
.p2align 5
L_f133_b11422:
    leaq -88(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f133_b11423:
    jmp L_f133_b11422
L_f133_b11428:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f133_b11434
L_f133_b11429:
    testq %r15, %r15
    ja L_f133_b11431
L_f133_b11432:
L_f133_b11433:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f133_b11434:
    leaq -1992(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -192(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_io_stdio__free_line
    leaq -192(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    je L_f133_b11443
L_f133_b11444:
L_f133_b11445:
    leaq -192(%rbp), %r10
    leaq -216(%rbp), %r11
    leaq L_str_431(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, -2056(%rbp)
    leaq -248(%rbp), %rbx
    leaq -192(%rbp), %r10
    leaq -264(%rbp), %r11
    leaq L_str_432(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -288(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -288(%rbp), %r10
    leaq -312(%rbp), %r11
    leaq L_str_433(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f133_b11449
    jmp L_f133_b11448
L_f133_b11447:
    jmp L_f133_b11418
L_f133_b11448:
    leaq -336(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -360(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -360(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -360(%rbp), %r10
    leaq -384(%rbp), %r11
    leaq L_str_434(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -360(%rbp), %r10
    movq %r10, %rdi
    movq -2056(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -360(%rbp), %r10
    leaq -400(%rbp), %r11
    leaq L_str_435(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $31, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -360(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -360(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f133_b11451
L_f133_b11449:
    leaq -288(%rbp), %r10
    leaq -432(%rbp), %r11
    leaq L_str_436(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f133_b11458
    jmp L_f133_b11457
.p2align 5
L_f133_b11450:
    jmp L_f133_b11520
L_f133_b11451:
    leaq -360(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11452:
L_f133_b11453:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11454:
L_f133_b11455:
    leaq -192(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11456:
    jmp L_f133_b11422
L_f133_b11457:
    leaq -456(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -480(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -480(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -480(%rbp), %r10
    leaq -504(%rbp), %r11
    leaq L_str_437(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -480(%rbp), %r10
    movq %r10, %rdi
    movq -2056(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -480(%rbp), %r10
    leaq -520(%rbp), %r11
    leaq L_str_438(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $100, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -480(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -480(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f133_b11460
L_f133_b11458:
    leaq -288(%rbp), %r10
    leaq -552(%rbp), %r11
    leaq L_str_439(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f133_b11463
    jmp L_f133_b11462
.p2align 5
L_f133_b11459:
    jmp L_f133_b11450
L_f133_b11460:
    leaq -480(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11461:
    jmp L_f133_b11459
L_f133_b11462:
    leaq -576(%rbp), %rbx
    leaq -192(%rbp), %r10
    leaq -592(%rbp), %r11
    leaq L_str_440(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -616(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -640(%rbp), %rbx
    leaq -616(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -656(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won_explain_title
    leaq -672(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -696(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -720(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -720(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -720(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_441(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -720(%rbp), %r10
    movq %r10, %rdi
    movq -2056(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -720(%rbp), %r10
    leaq -760(%rbp), %r11
    leaq L_str_442(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -720(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -720(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_443(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -720(%rbp), %r10
    leaq -616(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -720(%rbp), %r10
    leaq -792(%rbp), %r11
    leaq L_str_444(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -720(%rbp), %r10
    leaq -672(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -720(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_445(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -720(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -720(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -720(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f133_b11465
L_f133_b11463:
    leaq -288(%rbp), %r10
    leaq -840(%rbp), %r11
    leaq L_str_446(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f133_b11470
    jmp L_f133_b11469
.p2align 5
L_f133_b11464:
    jmp L_f133_b11459
L_f133_b11465:
    leaq -720(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11466:
L_f133_b11467:
    leaq -616(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11468:
    jmp L_f133_b11464
L_f133_b11469:
    leaq -864(%rbp), %rbx
    leaq -192(%rbp), %r10
    leaq -880(%rbp), %r11
    leaq L_str_447(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -904(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -936(%rbp), %rbx
    leaq -192(%rbp), %r10
    leaq -952(%rbp), %r11
    leaq L_str_448(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -976(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1008(%rbp), %rbx
    leaq -192(%rbp), %r10
    leaq -1024(%rbp), %r11
    leaq L_str_449(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -1048(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -904(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    movl $1, %r8d
    testq %r10, %r10
    je L_f133_b11472
    movq %r8, %r12
    jmp L_f133_b11473
L_f133_b11470:
    leaq -1704(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1728(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1728(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1728(%rbp), %r10
    leaq -1752(%rbp), %r11
    leaq L_str_458(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1728(%rbp), %r10
    movq %r10, %rdi
    movq -2056(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -1728(%rbp), %r10
    leaq -1768(%rbp), %r11
    leaq L_str_459(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $53, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1728(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1728(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f133_b11518
.p2align 5
L_f133_b11471:
    jmp L_f133_b11464
L_f133_b11473:
    movl $1, %r8d
    testq %r12, %r12
    je L_f133_b11474
    movq %r8, %r9
L_f133_b11475:
    movl $1, %r8d
    testq %r9, %r9
    je L_f133_b11476
    movq %r8, %r10
L_f133_b11477:
    testq %r10, %r10
    jne L_f133_b11478
L_f133_b11479:
L_f133_b11480:
    leaq -1184(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1208(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1216(%rbp)
    leaq -1208(%rbp), %r10
    leaq -1232(%rbp), %r11
    leaq L_str_452(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -1208(%rbp), %r10
    leaq -904(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    leaq -976(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f133_b11494
    jmp L_f133_b11493
L_f133_b11481:
    leaq -1104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11482:
L_f133_b11483:
    leaq -1048(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11484:
L_f133_b11485:
    leaq -976(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11486:
L_f133_b11487:
    leaq -904(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11488:
L_f133_b11489:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11490:
L_f133_b11491:
    leaq -192(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11492:
    jmp L_f133_b11418
L_f133_b11494:
.p2align 5
L_f133_b11495:
    leaq -1048(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f133_b11499
    jmp L_f133_b11498
L_f133_b11496:
    leaq -1296(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11497:
    jmp L_f133_b11495
L_f133_b11499:
.p2align 5
L_f133_b11500:
    leaq -1440(%rbp), %rbx
    leaq -88(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1456(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1208(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -1488(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -1512(%rbp), %rbx
    leaq -1488(%rbp), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -1536(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1544(%rbp)
    leaq -1568(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1592(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1600(%rbp)
    leaq -1592(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1592(%rbp), %r10
    leaq -1616(%rbp), %r11
    leaq L_str_455(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1592(%rbp), %r10
    movq %r10, %rdi
    movq -2056(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -1592(%rbp), %r10
    leaq -1632(%rbp), %r11
    leaq L_str_456(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1536(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f133_b11504
    jmp L_f133_b11503
L_f133_b11501:
    leaq -1384(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11502:
    jmp L_f133_b11500
L_f133_b11503:
    leaq -1592(%rbp), %r10
    leaq -1536(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1648(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    jmp L_f133_b11505
L_f133_b11504:
    leaq -1592(%rbp), %r10
    leaq -1664(%rbp), %r11
    leaq L_str_457(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
L_f133_b11505:
    leaq -1592(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1592(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movq -1600(%rbp), %r8
    testq %r8, %r8
    jne L_f133_b11506
L_f133_b11507:
    movq -1544(%rbp), %r8
    testq %r8, %r8
    jne L_f133_b11508
L_f133_b11509:
    movq -1216(%rbp), %r8
    testq %r8, %r8
    jne L_f133_b11510
L_f133_b11511:
L_f133_b11512:
    leaq -1048(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11513:
L_f133_b11514:
    leaq -976(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11515:
L_f133_b11516:
    leaq -904(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11517:
    jmp L_f133_b11471
L_f133_b11518:
    leaq -1728(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11519:
    jmp L_f133_b11471
L_f133_b11520:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11521:
L_f133_b11522:
    leaq -192(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f133_b11523:
    jmp L_f133_b11418
L_f133_b11424:
    leaq -168(%rbp), %r13
    movq -144(%rbp), %r14
    leaq -144(%rbp), %r8
    movq 8(%r8), %r15
    leaq -1968(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1992(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1992(%rbp), %rbx
    movq %rbx, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f133_b11429
    jmp L_f133_b11428
L_f133_b11431:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r15, %r8
    movq %r8, 8(%rbx)
    jmp L_f133_b11433
L_f133_b11443:
    leaq -192(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f133_b11447
L_f133_b11472:
    leaq -904(%rbp), %r10
    movq %r10, %rdi
    call won_has_leading_dash
    movq %rax, %r8
    movq %r8, %r12
    jmp L_f133_b11473
L_f133_b11474:
    leaq -976(%rbp), %r10
    movq %r10, %rdi
    call won_has_leading_dash
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f133_b11475
L_f133_b11476:
    leaq -1048(%rbp), %r11
    movq %r11, %rdi
    call won_has_leading_dash
    movq %rax, %r8
    movq %r8, %r10
    jmp L_f133_b11477
L_f133_b11478:
    leaq -1080(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1104(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1104(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1104(%rbp), %r10
    leaq -1128(%rbp), %r11
    leaq L_str_450(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1104(%rbp), %r10
    movq %r10, %rdi
    movq -2056(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -1104(%rbp), %r10
    leaq -1144(%rbp), %r11
    leaq L_str_451(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $51, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1104(%rbp), %r8
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f133_b11481
L_f133_b11493:
    leaq -1256(%rbp), %rbx
    leaq -1272(%rbp), %r10
    leaq L_str_453(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1296(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1296(%rbp), %r10
    leaq -976(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1320(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1208(%rbp), %r10
    leaq -1296(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    jmp L_f133_b11496
L_f133_b11498:
    leaq -1344(%rbp), %rbx
    leaq -1360(%rbp), %r10
    leaq L_str_454(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1384(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1384(%rbp), %r10
    leaq -1048(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1408(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1208(%rbp), %r10
    leaq -1384(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg_s
    jmp L_f133_b11501
L_f133_b11506:
    xorl %r8d, %r8d
    movq %r8, -1600(%rbp)
    leaq -1592(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f133_b11507
L_f133_b11508:
    xorl %r8d, %r8d
    movq %r8, -1544(%rbp)
    leaq -1536(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f133_b11509
L_f133_b11510:
    xorl %r8d, %r8d
    movq %r8, -1216(%rbp)
    leaq -1208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f133_b11511

.globl won_lsp_send
.p2align 4
won_lsp_send:
    pushq %rbp
    movq %rsp, %rbp
    subq $480, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %r8
L_f134_b11659:
    leaq -56(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -56(%rbp), %r8
    movq 8(%r8), %r9
    movq %r9, %rax
    movq %rax, -472(%rbp)
    leaq -88(%rbp), %r12
    leaq -104(%rbp), %r8
    leaq L_str_460(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $16, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -168(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -192(%rbp), %r13
    movq -168(%rbp), %r14
    leaq -168(%rbp), %r8
    movq 8(%r8), %r15
    leaq -232(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -256(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -256(%rbp), %rbx
    movq %rbx, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f134_b11664
L_f134_b11663:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f134_b11669
L_f134_b11664:
    testq %r15, %r15
    jbe L_f134_b11667
L_f134_b11666:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r15, %r8
    movq %r8, 8(%rbx)
    jmp L_f134_b11668
L_f134_b11667:
L_f134_b11668:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f134_b11669:
    leaq -256(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r12, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %rbx
    movq %rbx, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f134_b11681
L_f134_b11680:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f134_b11683
L_f134_b11681:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq 16(%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r12
    subq %r10, %r12
    movq -472(%rbp), %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_i64_to_str
    movq %rax, %r8
    movq 8(%rbx), %r10
    addq %r8, %r10
    movq %r10, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f134_b11683:
    leaq -128(%rbp), %rbx
    leaq -152(%rbp), %r8
    leaq L_str_461(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $4, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -368(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -368(%rbp), %r12
    leaq -368(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f134_b11687
L_f134_b11686:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f134_b11692
L_f134_b11687:
    testq %r13, %r13
    jbe L_f134_b11690
L_f134_b11689:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f134_b11691
L_f134_b11690:
L_f134_b11691:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f134_b11692:
    leaq -128(%rbp), %rbx
    leaq -56(%rbp), %r8
    leaq -424(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -424(%rbp), %r12
    leaq -424(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f134_b11697
L_f134_b11696:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f134_b11702
L_f134_b11697:
    testq %r13, %r13
    jbe L_f134_b11700
L_f134_b11699:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f134_b11701
L_f134_b11700:
L_f134_b11701:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f134_b11702:
    movq -128(%rbp), %r10
    leaq -128(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_write_stdout
    movq %rax, %r8
    leaq -128(%rbp), %rbx
    movq 16(%rbx), %r8
    testq %r8, %r8
    jbe L_f134_b11707
L_f134_b11706:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %rbx
    movq $0, (%rbx)
    jmp L_f134_b11708
L_f134_b11707:
L_f134_b11708:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_uri_to_path
.p2align 4
won_lsp_uri_to_path:
    pushq %rbp
    movq %rsp, %rbp
    subq $432, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r12
L_f135_b11762:
    leaq -64(%rbp), %r8
    leaq L_str_462(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -136(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -136(%rbp), %r8
    movq 8(%r8), %r10
    movq 8(%r12), %r8
    cmpq %r8, %r10
    jbe L_f135_b11765
L_f135_b11764:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f135_b11775
L_f135_b11765:
    movq (%r12), %r11
    movq -136(%rbp), %r13
    cmpq %r10, %r10
    je L_f135_b11769
L_f135_b11768:
    xorl %r8d, %r8d
    movq %r8, %rdi
    jmp L_f135_b11774
L_f135_b11769:
    testq %r10, %r10
    jne L_f135_b11772
L_f135_b11771:
    movl $1, %r8d
    movq %r8, %rdi
    jmp L_f135_b11774
L_f135_b11772:
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %rdi
L_f135_b11774:
    movq %rdi, %r9
L_f135_b11775:
    testq %r9, %r9
    je L_f135_b11794
L_f135_b11776:
    leaq -88(%rbp), %r13
    movq (%r12), %r8
    movl $7, %r9d
    movq %r8, %rax
    addq %r9, %rax
    movq %rax, -424(%rbp)
    movq 8(%r12), %r8
    leaq -7(%r8), %r15
    leaq -216(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -240(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -240(%rbp), %r14
    movq %r14, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f135_b11780
L_f135_b11779:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f135_b11785
L_f135_b11780:
    testq %r15, %r15
    jbe L_f135_b11783
L_f135_b11782:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -424(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %r15, %r8
    movq %r8, 8(%r14)
    jmp L_f135_b11784
L_f135_b11783:
L_f135_b11784:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f135_b11785:
    leaq -240(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %rbx, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f135_b11794:
    leaq -112(%rbp), %r13
    movq (%r12), %r14
    movq 8(%r12), %r15
    leaq -336(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -360(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -360(%rbp), %r12
    movq %r12, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f135_b11799
L_f135_b11798:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f135_b11804
L_f135_b11799:
    testq %r15, %r15
    jbe L_f135_b11802
L_f135_b11801:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r15, %r8
    movq %r8, 8(%r12)
    jmp L_f135_b11803
L_f135_b11802:
L_f135_b11803:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f135_b11804:
    leaq -360(%rbp), %r8
    movq %r13, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %rbx, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_publish_diagnostics
.p2align 4
won_lsp_publish_diagnostics:
    pushq %rbp
    movq %rsp, %rbp
    subq $1312, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r12
L_f136_b15544:
    leaq -80(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -104(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %r13
    movq %r13, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15547
L_f136_b15546:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15549
L_f136_b15547:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%r13), %r8
    addq $1, %r8
    movq %r8, 8(%r13)
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15549:
    leaq -104(%rbp), %r13
    leaq -128(%rbp), %r8
    leaq L_str_463(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $68, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -896(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -896(%rbp), %r14
    leaq -896(%rbp), %r8
    movq 8(%r8), %r15
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15553
L_f136_b15552:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15558
L_f136_b15553:
    testq %r15, %r15
    ja L_f136_b15555
L_f136_b15556:
L_f136_b15557:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15558:
    leaq -104(%rbp), %r13
    movq %r13, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15562
L_f136_b15561:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15564
L_f136_b15562:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%r13), %r8
    addq $1, %r8
    movq %r8, 8(%r13)
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15564:
    leaq -104(%rbp), %r13
    leaq -144(%rbp), %r8
    leaq L_str_464(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -968(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -968(%rbp), %r14
    leaq -968(%rbp), %r8
    movq 8(%r8), %r15
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15568
L_f136_b15567:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15573
L_f136_b15568:
    testq %r15, %r15
    ja L_f136_b15570
L_f136_b15571:
L_f136_b15572:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15573:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movq %rbx, %rsi
    call won_json_escape_into
    leaq -104(%rbp), %rbx
    leaq -160(%rbp), %r8
    leaq L_str_465(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $17, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -1024(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -1024(%rbp), %r13
    leaq -1024(%rbp), %r8
    movq 8(%r8), %r14
    movq %rbx, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15578
L_f136_b15577:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15583
L_f136_b15578:
    testq %r14, %r14
    ja L_f136_b15580
L_f136_b15581:
L_f136_b15582:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15583:
    leaq -184(%rbp), %rbx
    movq (%r12), %r13
    movq 8(%r12), %r14
    leaq -1096(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1120(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1120(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15588
L_f136_b15587:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15593
L_f136_b15588:
    testq %r14, %r14
    ja L_f136_b15590
L_f136_b15591:
L_f136_b15592:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15593:
    leaq -1120(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -208(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -208(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f136_b15593_else
    jmp L_f136_b15602
L_f136_b15593_else:
    movq %r8, %r9
    jmp L_f136_b15608
L_f136_b15602:
    leaq -208(%rbp), %r8
    movq 8(%r8), %r10
    testq %r10, %r10
    jne L_f136_b15605
L_f136_b15604:
    xorl %r10d, %r10d
    movq %r10, %r11
    jmp L_f136_b15607
L_f136_b15605:
    movq (%r8), %r10
    movzbq (%r10), %r8
    cmpq $45, %r8
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r11
L_f136_b15607:
    testq %r11, %r11
    sete %al
    movzbq %al, %r8
    movq %r8, %r9
L_f136_b15608:
    xorl %r8d, %r8d
    testq %r9, %r9
    je L_f136_b15608_else
    jmp L_f136_b15609
L_f136_b15608_else:
    movq %r8, %r10
    jmp L_f136_b15612
L_f136_b15609:
    leaq -208(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -232(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
L_f136_b15610:
    leaq -1208(%rbp), %r8
    movq %r8, %rdi
    movq %r11, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -1208(%rbp), %r11
    leaq -1208(%rbp), %r8
    movq 8(%r8), %rbx
    movq %r11, %rdi
    movq %rbx, %rsi
    xorl %eax, %eax
    call won_rt_fs_is_file
    movq %rax, %r8
L_f136_b15611:
    movq %r8, %r10
L_f136_b15612:
    testq %r10, %r10
    je L_f136_b15634
    jmp L_f136_b15613
L_f136_b15614:
    leaq -1240(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 8(%rbx), %r8
    testq %r8, %r8
    jbe L_f136_b15621
L_f136_b15615:
L_f136_b15616:
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15618
L_f136_b15617:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15620
L_f136_b15618:
L_f136_b15619:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15620:
    jmp L_f136_b15622
L_f136_b15621:
L_f136_b15622:
    leaq -1240(%rbp), %r8
L_f136_b15623:
    leaq -1280(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -1280(%rbp), %r13
    leaq -1280(%rbp), %r8
    movq 8(%r8), %r14
L_f136_b15624:
    movq %rbx, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15626
L_f136_b15625:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f136_b15631
L_f136_b15626:
L_f136_b15627:
    testq %r14, %r14
    ja L_f136_b15628
L_f136_b15629:
L_f136_b15630:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f136_b15631:
L_f136_b15632:
L_f136_b15633:
    leaq -336(%rbp), %r10
    leaq -376(%rbp), %r11
    leaq L_str_467(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_push_arg
    leaq -336(%rbp), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    call won_push_arg_s
    leaq -408(%rbp), %rbx
    leaq -280(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -424(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -336(%rbp), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_exec_cmd
    leaq -456(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq 24(%rsi), %rax
    movq %rax, 24(%rdi)
    leaq -480(%rbp), %rbx
    leaq -456(%rbp), %r10
    leaq -496(%rbp), %r11
    leaq L_str_468(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -520(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -520(%rbp), %r10
    leaq -544(%rbp), %r11
    leaq L_str_469(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f136_b15637
    jmp L_f136_b15636
L_f136_b15634:
.p2align 5
L_f136_b15635:
    leaq -104(%rbp), %r10
    leaq -840(%rbp), %r11
    leaq L_str_483(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -856(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
    jmp L_f136_b15653
L_f136_b15637:
.p2align 5
L_f136_b15638:
    jmp L_f136_b15647
L_f136_b15639:
    leaq -1(%rbx), %r9
    movq %r9, %r13
    jmp L_f136_b15641
L_f136_b15640:
    movq %rbx, %r13
L_f136_b15641:
    testq %r12, %r12
    jle L_f136_b15643
L_f136_b15642:
    leaq -1(%r12), %r9
    movq %r9, %r14
    jmp L_f136_b15644
L_f136_b15643:
    movq %r12, %r14
L_f136_b15644:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -680(%rbp), %r11
    leaq L_str_473(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -696(%rbp), %r11
    leaq L_str_474(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -712(%rbp), %r11
    leaq L_str_475(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -728(%rbp), %r11
    leaq L_str_476(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_477(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -760(%rbp), %r11
    leaq L_str_478(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_479(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $13, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    addq $1, %r14
    movq %r10, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -792(%rbp), %r11
    leaq L_str_480(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $38, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -656(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -104(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_481(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $28, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -656(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -104(%rbp), %r10
    leaq -824(%rbp), %r11
    leaq L_str_482(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
L_f136_b15645:
    leaq -656(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f136_b15646:
    jmp L_f136_b15638
L_f136_b15647:
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f136_b15648:
L_f136_b15649:
    leaq -336(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f136_b15650:
L_f136_b15651:
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f136_b15652:
    jmp L_f136_b15635
L_f136_b15653:
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f136_b15654:
L_f136_b15655:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f136_b15656
L_f136_b15555:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f136_b15557
L_f136_b15570:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f136_b15572
L_f136_b15580:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r14, %r8
    movq %r8, 8(%rbx)
    jmp L_f136_b15582
L_f136_b15590:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f136_b15592
L_f136_b15613:
    leaq -256(%rbp), %rbx
    movq %rbx, %rdi
    call won_resolve_wonc
    leaq -280(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -312(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -336(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -336(%rbp), %rbx
    leaq -360(%rbp), %r8
    leaq L_str_466(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $5, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    jmp L_f136_b15614
L_f136_b15628:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r14, %r8
    movq %r8, 8(%rbx)
    jmp L_f136_b15630
L_f136_b15636:
    leaq -456(%rbp), %r10
    leaq -560(%rbp), %r11
    leaq L_str_470(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, %rbx
    leaq -456(%rbp), %r10
    leaq -584(%rbp), %r11
    leaq L_str_471(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, %r12
    leaq -616(%rbp), %r13
    leaq -456(%rbp), %r10
    leaq -632(%rbp), %r11
    leaq L_str_472(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -656(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %rbx, %rbx
    jle L_f136_b15640
    jmp L_f136_b15639
L_f136_b15656:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_emit_symbols
.p2align 4
won_lsp_emit_symbols:
    pushq %rbp
    movq %rsp, %rbp
    subq $1136, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1056(%rbp)
    movq %rsi, -1064(%rbp)
    movq %rdx, %r13
L_f137_b12600:
    leaq -88(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -112(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r14
    movq %r14, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f137_b12603
L_f137_b12602:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f137_b12605
L_f137_b12603:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%r14), %r8
    addq $1, %r8
    movq %r8, 8(%r14)
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f137_b12605:
    leaq -112(%rbp), %r14
    leaq -136(%rbp), %r8
    leaq L_str_484(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $21, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -928(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -928(%rbp), %r15
    leaq -928(%rbp), %r8
    movq 8(%r8), %rbx
    movq %r14, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f137_b12609
L_f137_b12608:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f137_b12614
L_f137_b12609:
    testq %rbx, %rbx
    ja L_f137_b12611
L_f137_b12612:
L_f137_b12613:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f137_b12614:
    leaq -112(%rbp), %rbx
    movq %rbx, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f137_b12618
L_f137_b12617:
    xorl %r8d, %r8d
    movq %r8, %r9
L_f137_b12620:
    leaq -112(%rbp), %rbx
    leaq -152(%rbp), %r8
    leaq L_str_485(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $11, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -1016(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -1016(%rbp), %r14
    leaq -1016(%rbp), %r8
    movq 8(%r8), %r15
    movq %rbx, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f137_b12624
L_f137_b12623:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f137_b12629
L_f137_b12624:
    testq %r15, %r15
    ja L_f137_b12626
L_f137_b12627:
L_f137_b12628:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f137_b12629:
    leaq -176(%rbp), %rbx
    movq (%r13), %r10
    movq 8(%r13), %r11
    movq %rbx, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -200(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -200(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f137_b12629_else
    jmp L_f137_b12631
L_f137_b12629_else:
    movq %r8, %r9
L_f137_b12632:
    testq %r9, %r9
    jne L_f137_b12633
L_f137_b12634:
.p2align 5
L_f137_b12635:
    leaq -112(%rbp), %r10
    leaq -872(%rbp), %r11
    leaq L_str_506(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -112(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -888(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
    leaq -200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
.p2align 5
L_f137_b12636:
    leaq -288(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %rbx
    jae L_f137_b12638
L_f137_b12637:
    movq %rbx, %r15
.p2align 5
L_f137_b12639:
    leaq -288(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r15
    jae L_f137_b12641
L_f137_b12640:
    movq -288(%rbp), %r9
    movzbq (%r9,%r15,1), %r8
    cmpq $10, %r8
    jne L_f137_b12643
    jmp L_f137_b12642
.p2align 5
L_f137_b12641:
    leaq -360(%rbp), %r12
    movq -288(%rbp), %r9
    movq %r9, %r10
    addq %rbx, %r10
    movq %r15, %r11
    subq %rbx, %r11
    movq %r12, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -384(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -416(%rbp), %r12
    leaq -384(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -440(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $0, -1080(%rbp)
    movq $0, -1072(%rbp)
    leaq -440(%rbp), %r10
    leaq -480(%rbp), %r11
    leaq L_str_486(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    je L_f137_b12646
    jmp L_f137_b12645
L_f137_b12642:
    jmp L_f137_b12641
L_f137_b12643:
L_f137_b12644:
    addq $1, %r15
    jmp L_f137_b12639
L_f137_b12645:
    movl $12, %r8d
    movl $3, %r9d
    movq %r8, -1088(%rbp)
    movq %r9, %r12
.p2align 5
L_f137_b12647:
    movq -1088(%rbp), %rax
    testq %rax, %rax
    setg %al
    movzbq %al, %r11
    xorl %r10d, %r10d
    testq %r11, %r11
    je L_f137_b12647_else
    jmp L_f137_b12669
L_f137_b12647_else:
    movq %r10, %r8
    jmp L_f137_b12670
L_f137_b12648:
    movl $12, %r10d
    movl $7, %r11d
    movq %r10, %r9
    movq %r11, %r12
.p2align 5
L_f137_b12650:
    movq %r9, -1088(%rbp)
    jmp L_f137_b12647
L_f137_b12651:
    movl $23, %r10d
    movl $7, %r11d
    movq %r10, %r9
    movq %r11, %r12
.p2align 5
L_f137_b12653:
    jmp L_f137_b12650
L_f137_b12654:
    movl $23, %r10d
    movl $11, %r11d
    movq %r10, %r9
    movq %r11, %r12
.p2align 5
L_f137_b12656:
    jmp L_f137_b12653
L_f137_b12657:
    movl $10, %r10d
    movl $5, %r11d
    movq %r10, %r9
    movq %r11, %r12
.p2align 5
L_f137_b12659:
    jmp L_f137_b12656
L_f137_b12660:
    movl $10, %r10d
    movl $9, %r11d
    movq %r10, %r9
    movq %r11, %r12
.p2align 5
L_f137_b12662:
    jmp L_f137_b12659
L_f137_b12663:
    movl $11, %r10d
    movl $6, %r11d
    movq %r10, %r9
    movq %r11, %r12
.p2align 5
L_f137_b12665:
    jmp L_f137_b12662
L_f137_b12666:
    movl $11, %r10d
    movl $10, %r11d
    movq %r10, %r9
    movq %r11, %r12
    jmp L_f137_b12668
L_f137_b12667:
    movq -1080(%rbp), %r9
    movq -1072(%rbp), %r12
L_f137_b12668:
    jmp L_f137_b12665
L_f137_b12669:
    leaq -440(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %r12
    setb %al
    movzbq %al, %r9
    movq %r9, %r8
L_f137_b12670:
    testq %r8, %r8
    je L_f137_b12672
L_f137_b12671:
    movq %r12, -600(%rbp)
    jmp L_f137_b12674
L_f137_b12672:
    movq %r14, -1096(%rbp)
.p2align 5
L_f137_b12673:
    movq %r13, %rax
    addq $1, %rax
    movq %rax, -1104(%rbp)
    movq %r15, %rax
    addq $1, %rax
    movq %rax, -1112(%rbp)
    jmp L_f137_b12694
.p2align 5
L_f137_b12674:
    movq -600(%rbp), %r9
    leaq -440(%rbp), %r10
    movq 8(%r10), %r11
    cmpq %r11, %r9
    jae L_f137_b12676
L_f137_b12675:
    xorl %r9d, %r9d
    movq %r9, -608(%rbp)
    movq -440(%rbp), %r10
    movq -600(%rbp), %r9
    movzbq (%r10,%r9,1), %r9
    movq %r9, -608(%rbp)
    movzbq %r9b, %r9
    cmpq $40, %r9
    sete %al
    movzbq %al, %r11
    movl $1, %r9d
    testq %r11, %r11
    je L_f137_b12677
    movq %r9, %r10
    jmp L_f137_b12678
.p2align 5
L_f137_b12676:
    movq -600(%rbp), %r9
    cmpq %r12, %r9
    jbe L_f137_b12687
    jmp L_f137_b12686
L_f137_b12677:
    movq -608(%rbp), %r9
    movzbq %r9b, %r9
    cmpq $58, %r9
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r10
L_f137_b12678:
    movl $1, %r9d
    testq %r10, %r10
    je L_f137_b12679
    movq %r9, %r11
    jmp L_f137_b12680
L_f137_b12679:
    movq -608(%rbp), %r9
    movzbq %r9b, %r9
    cmpq $91, %r9
    sete %al
    movzbq %al, %rsi
    movq %rsi, %r11
L_f137_b12680:
    movl $1, %r9d
    testq %r11, %r11
    je L_f137_b12681
    movq %r9, %rdi
    jmp L_f137_b12682
L_f137_b12681:
    movq -608(%rbp), %r9
    movzbq %r9b, %r9
    cmpq $32, %r9
    sete %al
    movzbq %al, %rsi
    movq %rsi, %rdi
L_f137_b12682:
    testq %rdi, %rdi
    je L_f137_b12684
L_f137_b12683:
    jmp L_f137_b12676
L_f137_b12684:
L_f137_b12685:
    movq -600(%rbp), %r9
    addq $1, %r9
    movq %r9, -600(%rbp)
    jmp L_f137_b12674
L_f137_b12687:
    movq %r14, %r8
.p2align 5
L_f137_b12688:
    movq %r8, -1096(%rbp)
    jmp L_f137_b12673
L_f137_b12690:
L_f137_b12691:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -696(%rbp), %r11
    leaq L_str_495(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $8, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -656(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -112(%rbp), %r10
    leaq -712(%rbp), %r11
    leaq L_str_496(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $9, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movq -1088(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -728(%rbp), %r11
    leaq L_str_497(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $12, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_498(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movq -1064(%rbp), %rsi
    call won_json_escape_into
    leaq -112(%rbp), %r10
    leaq -760(%rbp), %r11
    leaq L_str_499(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $10, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_500(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $8, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -792(%rbp), %r11
    leaq L_str_501(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_502(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $14, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -824(%rbp), %r11
    leaq L_str_503(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -840(%rbp), %r11
    leaq L_str_504(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r9
    leaq -112(%rbp), %r10
    leaq -856(%rbp), %r11
    leaq L_str_505(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $13, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq -600(%rbp), %r9
    subq %r12, %r9
    movq %r9, %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r9
    movq %r14, %rax
    addq $1, %rax
    movq %rax, -1128(%rbp)
    movq -664(%rbp), %r9
    testq %r9, %r9
    jne L_f137_b12692
L_f137_b12693:
    movq -1128(%rbp), %r8
    jmp L_f137_b12688
L_f137_b12694:
    leaq -440(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f137_b12695:
L_f137_b12696:
    leaq -384(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f137_b12697:
    movq -1112(%rbp), %rbx
    movq -1104(%rbp), %r13
    movq -1096(%rbp), %r14
    jmp L_f137_b12636
L_f137_b12699:
    jmp L_f137_b12635
L_f137_b12611:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r15, %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %rbx, %r8
    movq %r8, 8(%r14)
    jmp L_f137_b12613
L_f137_b12618:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq 16(%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r14
    subq %r10, %r14
    movq -1056(%rbp), %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_i64_to_str
    movq %rax, %r8
    movq 8(%rbx), %r10
    addq %r8, %r10
    movq %r10, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f137_b12620
L_f137_b12626:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r15, %r8
    movq %r8, 8(%rbx)
    jmp L_f137_b12628
L_f137_b12631:
    leaq -200(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r10
    movq (%r11), %r8
    leaq -224(%rbp), %r11
    movq %r10, (%r11)
    movq %r8, 8(%r11)
    movq %r11, %rdi
    call won___won_mod_std_fs_fs__is_file
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f137_b12632
L_f137_b12633:
    leaq -248(%rbp), %rbx
    leaq -200(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -264(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %rbx, %rdi
    movq %r10, %rsi
    call won___won_mod_std_fs_fs__read_to_string
    leaq -288(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %r8d, %r8d
    xorl %r9d, %r9d
    xorl %r10d, %r10d
    movq %r8, %rbx
    movq %r9, %r13
    movq %r10, %r14
    jmp L_f137_b12636
L_f137_b12638:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f137_b12699
L_f137_b12646:
    leaq -440(%rbp), %r10
    leaq -496(%rbp), %r11
    leaq L_str_487(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    jne L_f137_b12648
L_f137_b12649:
    leaq -440(%rbp), %r10
    leaq -512(%rbp), %r11
    leaq L_str_488(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $7, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %rdi
    testq %rdi, %rdi
    jne L_f137_b12651
L_f137_b12652:
    leaq -440(%rbp), %r10
    leaq -528(%rbp), %r11
    leaq L_str_489(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $11, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %rdi
    testq %rdi, %rdi
    jne L_f137_b12654
L_f137_b12655:
    leaq -440(%rbp), %r10
    leaq -544(%rbp), %r11
    leaq L_str_490(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $5, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %rdi
    testq %rdi, %rdi
    jne L_f137_b12657
L_f137_b12658:
    leaq -440(%rbp), %r10
    leaq -560(%rbp), %r11
    leaq L_str_491(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $9, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %rdi
    testq %rdi, %rdi
    jne L_f137_b12660
L_f137_b12661:
    leaq -440(%rbp), %r10
    leaq -576(%rbp), %r11
    leaq L_str_492(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $6, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %rdi
    testq %rdi, %rdi
    jne L_f137_b12663
L_f137_b12664:
    leaq -440(%rbp), %r10
    leaq -592(%rbp), %r11
    leaq L_str_493(%rip), %rdi
    movq %rdi, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rsi
    movl $10, %edi
    movq %rdi, %rcx
    movq %rcx, (%rsi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %rdi
    testq %rdi, %rdi
    je L_f137_b12667
    jmp L_f137_b12666
L_f137_b12686:
    leaq -632(%rbp), %rax
    movq %rax, -1120(%rbp)
    movq -440(%rbp), %r10
    addq %r12, %r10
    movq -600(%rbp), %r9
    movq %r9, %r11
    subq %r12, %r11
    movq -1120(%rbp), %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -656(%rbp), %r9
    movq %r9, %rdi
    movq -1120(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -664(%rbp)
    testq %r14, %r14
    jle L_f137_b12690
L_f137_b12689:
    leaq -112(%rbp), %r10
    leaq -680(%rbp), %r11
    leaq L_str_494(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $1, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r9
    jmp L_f137_b12691
L_f137_b12692:
    xorl %r9d, %r9d
    movq %r9, -664(%rbp)
    leaq -656(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f137_b12693

.globl won_is_ident_byte
.p2align 4
won_is_ident_byte:
    subq $8, %rsp
    movq %rdi, %r8
L_f138_b2513:
    movzbq %r8b, %r8
    cmpq $65, %r8
    setae %al
    movzbq %al, %r10
    xorl %r9d, %r9d
    testq %r10, %r10
    je L_f138_b2513_else
    jmp L_f138_b2514
L_f138_b2513_else:
    movq %r9, %r11
    jmp L_f138_b2515
L_f138_b2514:
    cmpq $90, %r8
    setbe %al
    movzbq %al, %r10
    movq %r10, %r11
L_f138_b2515:
    movl $1, %r9d
    testq %r11, %r11
    je L_f138_b2516
    movq %r9, %r10
    jmp L_f138_b2517
L_f138_b2516:
    cmpq $97, %r8
    setae %al
    movzbq %al, %r11
    xorl %r9d, %r9d
    testq %r11, %r11
    je L_f138_b2516_else
    jmp L_f138_b2518
L_f138_b2516_else:
    movq %r9, %r10
    jmp L_f138_b2519
.p2align 5
L_f138_b2517:
    movl $1, %r11d
    testq %r10, %r10
    je L_f138_b2520
    movq %r11, %r9
    jmp L_f138_b2521
L_f138_b2518:
    cmpq $122, %r8
    setbe %al
    movzbq %al, %rdi
    movq %rdi, %r10
L_f138_b2519:
    jmp L_f138_b2517
L_f138_b2520:
    cmpq $48, %r8
    setae %al
    movzbq %al, %r11
    xorl %r10d, %r10d
    testq %r11, %r11
    je L_f138_b2520_else
    jmp L_f138_b2522
L_f138_b2520_else:
    movq %r10, %r9
    jmp L_f138_b2523
.p2align 5
L_f138_b2521:
    movl $1, %r11d
    testq %r9, %r9
    je L_f138_b2524
    movq %r11, %r10
    jmp L_f138_b2525
L_f138_b2522:
    cmpq $57, %r8
    setbe %al
    movzbq %al, %rdi
    movq %rdi, %r9
L_f138_b2523:
    jmp L_f138_b2521
L_f138_b2524:
    cmpq $95, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %r10
L_f138_b2525:
    testq %r10, %r10
    je L_f138_b2527
L_f138_b2526:
    movl $1, %eax
    addq $8, %rsp
    ret
L_f138_b2527:
    xorl %eax, %eax
    addq $8, %rsp
    ret

.globl won_lsp_ident_at
.p2align 4
won_lsp_ident_at:
    pushq %rbp
    movq %rsp, %rbp
    subq $512, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -288(%rbp)
    movq %rsi, %r12
    movq %rdx, %r8
    movq %rcx, -272(%rbp)
L_f139_b12926:
    leaq -88(%rbp), %r10
    movq $0, (%r10)
    leaq 8(%r10), %rdi
    movq $0, (%rdi)
    leaq 16(%r10), %rdi
    movq $0, (%rdi)
    leaq -112(%rbp), %r11
    movq %r11, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    testq %r8, %r8
    setl %al
    movzbq %al, %r11
    movl $1, %r10d
    testq %r11, %r11
    je L_f139_b12927
    movq %r10, %rdi
    jmp L_f139_b12928
L_f139_b12927:
    movq -272(%rbp), %rax
    testq %rax, %rax
    setl %al
    movzbq %al, %r11
    movq %r11, %rdi
L_f139_b12928:
    testq %rdi, %rdi
    jne L_f139_b12929
L_f139_b12930:
    xorl %r10d, %r10d
    xorl %r11d, %r11d
    movq %r10, %r13
    movq %r11, %r14
.p2align 5
L_f139_b12939:
    movq 8(%r12), %rdi
    cmpq %rdi, %r13
    jae L_f139_b12941
L_f139_b12940:
    movq %r13, %rdx
    jmp L_f139_b12942
.p2align 5
L_f139_b12941:
    leaq -112(%rbp), %r11
    movq -288(%rbp), %rdi
    movq %r11, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
.p2align 5
L_f139_b12942:
    movq 8(%r12), %r11
    cmpq %r11, %rdx
    jae L_f139_b12944
L_f139_b12943:
    movq (%r12), %r11
    movzbq (%r11,%rdx,1), %rdi
    cmpq $10, %rdi
    jne L_f139_b12946
    jmp L_f139_b12945
.p2align 5
L_f139_b12944:
    cmpq %r8, %r14
    jne L_f139_b12949
    jmp L_f139_b12948
L_f139_b12945:
    jmp L_f139_b12944
L_f139_b12946:
    addq $1, %rdx
    jmp L_f139_b12942
L_f139_b12948:
    movq %rdx, %r15
    subq %r13, %r15
    movq -272(%rbp), %rax
    movq %rax, -280(%rbp)
    movq -280(%rbp), %rax
    cmpq %r15, %rax
    setae %al
    movzbq %al, %r11
    xorl %edi, %edi
    testq %r11, %r11
    je L_f139_b12948_else
    jmp L_f139_b12951
L_f139_b12948_else:
    movq %rdi, -304(%rbp)
    jmp L_f139_b12952
L_f139_b12949:
    addq $1, %r14
    leaq 1(%rdx), %r13
    jmp L_f139_b12939
L_f139_b12951:
    testq %r15, %r15
    seta %al
    movzbq %al, %rdi
    movq %rdi, -304(%rbp)
L_f139_b12952:
    movq -304(%rbp), %rax
    testq %rax, %rax
    je L_f139_b12954
L_f139_b12953:
    leaq -1(%r15), %rdi
    movq %rdi, %r9
    jmp L_f139_b12955
L_f139_b12954:
    movq -280(%rbp), %r9
L_f139_b12955:
    cmpq %r15, %r9
    jae L_f139_b12974
L_f139_b12956:
    movq (%r12), %r11
    movq %r13, %rdi
    addq %r9, %rdi
    movzbq (%r11,%rdi,1), %rax
    movq %rax, -296(%rbp)
    movq -296(%rbp), %rax
    movzbq %al, %rax
    movq %rax, %r11
    cmpq $65, %r11
    setae %al
    movzbq %al, %rsi
    movq $0, -320(%rbp)
    testq %rsi, %rsi
    je L_f139_b12956_else
    jmp L_f139_b12958
L_f139_b12956_else:
    movq -320(%rbp), %rdi
    jmp L_f139_b12959
L_f139_b12958:
    cmpq $90, %r11
    setbe %al
    movzbq %al, %rax
    movq %rax, -328(%rbp)
    movq -328(%rbp), %rdi
L_f139_b12959:
    movq $1, -336(%rbp)
    testq %rdi, %rdi
    je L_f139_b12960
    movq -336(%rbp), %rsi
    jmp L_f139_b12961
L_f139_b12960:
    cmpq $97, %r11
    setae %al
    movzbq %al, %rax
    movq %rax, -344(%rbp)
    xorl %edi, %edi
    movq -344(%rbp), %rax
    testq %rax, %rax
    je L_f139_b12960_else
    jmp L_f139_b12962
L_f139_b12960_else:
    movq %rdi, %rsi
    jmp L_f139_b12963
.p2align 5
L_f139_b12961:
    movq $1, -352(%rbp)
    testq %rsi, %rsi
    je L_f139_b12964
    movq -352(%rbp), %rdi
    jmp L_f139_b12965
L_f139_b12962:
    cmpq $122, %r11
    setbe %al
    movzbq %al, %rax
    movq %rax, -368(%rbp)
    movq -368(%rbp), %rsi
L_f139_b12963:
    jmp L_f139_b12961
L_f139_b12964:
    cmpq $48, %r11
    setae %al
    movzbq %al, %rax
    movq %rax, -376(%rbp)
    xorl %esi, %esi
    movq -376(%rbp), %rax
    testq %rax, %rax
    je L_f139_b12964_else
    jmp L_f139_b12966
L_f139_b12964_else:
    movq %rsi, %rdi
    jmp L_f139_b12967
.p2align 5
L_f139_b12965:
    movq $1, -384(%rbp)
    testq %rdi, %rdi
    je L_f139_b12968
    movq -384(%rbp), %rsi
    jmp L_f139_b12969
L_f139_b12966:
    cmpq $57, %r11
    setbe %al
    movzbq %al, %rax
    movq %rax, -400(%rbp)
    movq -400(%rbp), %rdi
L_f139_b12967:
    jmp L_f139_b12965
L_f139_b12968:
    cmpq $95, %r11
    sete %al
    movzbq %al, %rax
    movq %rax, -408(%rbp)
    movq -408(%rbp), %rsi
L_f139_b12969:
    testq %rsi, %rsi
    je L_f139_b12971
L_f139_b12970:
    movl $1, %r11d
    movq %r11, %rdi
    jmp L_f139_b12973
L_f139_b12971:
    xorl %r11d, %r11d
    movq %r11, %rdi
L_f139_b12973:
    testq %rdi, %rdi
    sete %al
    movzbq %al, %r11
    xorl %edi, %edi
    testq %r11, %r11
    je L_f139_b12973_else
    jmp L_f139_b12976
L_f139_b12973_else:
    movq %rdi, -312(%rbp)
    jmp L_f139_b12977
L_f139_b12974:
.p2align 5
L_f139_b12975:
    jmp L_f139_b12941
L_f139_b12976:
    testq %r9, %r9
    seta %al
    movzbq %al, %rdi
    movq %rdi, -312(%rbp)
L_f139_b12977:
    movq -312(%rbp), %rax
    testq %rax, %rax
    je L_f139_b12979
L_f139_b12978:
    leaq -1(%r9), %rdi
    movq (%r12), %r11
    movq %r13, %rsi
    addq %rdi, %rsi
    movzbq (%r11,%rsi,1), %rsi
    movq %rdi, %r10
    movq %rsi, %r11
    jmp L_f139_b12980
L_f139_b12979:
    movq %r9, %r10
    movq -296(%rbp), %r11
L_f139_b12980:
    movzbq %r11b, %r11
    cmpq $65, %r11
    setae %al
    movzbq %al, %rsi
    movq $0, -416(%rbp)
    testq %rsi, %rsi
    je L_f139_b12980_else
    jmp L_f139_b12982
L_f139_b12980_else:
    movq -416(%rbp), %rdi
    jmp L_f139_b12983
L_f139_b12982:
    cmpq $90, %r11
    setbe %al
    movzbq %al, %rax
    movq %rax, -424(%rbp)
    movq -424(%rbp), %rdi
L_f139_b12983:
    movq $1, -432(%rbp)
    testq %rdi, %rdi
    je L_f139_b12984
    movq -432(%rbp), %rsi
    jmp L_f139_b12985
L_f139_b12984:
    cmpq $97, %r11
    setae %al
    movzbq %al, %rax
    movq %rax, -440(%rbp)
    xorl %edi, %edi
    movq -440(%rbp), %rax
    testq %rax, %rax
    je L_f139_b12984_else
    jmp L_f139_b12986
L_f139_b12984_else:
    movq %rdi, %rsi
    jmp L_f139_b12987
.p2align 5
L_f139_b12985:
    movq $1, -448(%rbp)
    testq %rsi, %rsi
    je L_f139_b12988
    movq -448(%rbp), %rdi
    jmp L_f139_b12989
L_f139_b12986:
    cmpq $122, %r11
    setbe %al
    movzbq %al, %rax
    movq %rax, -464(%rbp)
    movq -464(%rbp), %rsi
L_f139_b12987:
    jmp L_f139_b12985
L_f139_b12988:
    cmpq $48, %r11
    setae %al
    movzbq %al, %rax
    movq %rax, -472(%rbp)
    xorl %esi, %esi
    movq -472(%rbp), %rax
    testq %rax, %rax
    je L_f139_b12988_else
    jmp L_f139_b12990
L_f139_b12988_else:
    movq %rsi, %rdi
    jmp L_f139_b12991
.p2align 5
L_f139_b12989:
    movq $1, -480(%rbp)
    testq %rdi, %rdi
    je L_f139_b12992
    movq -480(%rbp), %rsi
    jmp L_f139_b12993
L_f139_b12990:
    cmpq $57, %r11
    setbe %al
    movzbq %al, %rax
    movq %rax, -496(%rbp)
    movq -496(%rbp), %rdi
L_f139_b12991:
    jmp L_f139_b12989
L_f139_b12992:
    cmpq $95, %r11
    sete %al
    movzbq %al, %rax
    movq %rax, -504(%rbp)
    movq -504(%rbp), %rsi
L_f139_b12993:
    testq %rsi, %rsi
    je L_f139_b12995
L_f139_b12994:
    movl $1, %r11d
    movq %r11, %rdi
    jmp L_f139_b12997
L_f139_b12995:
    xorl %r11d, %r11d
    movq %r11, %rdi
L_f139_b12997:
    testq %rdi, %rdi
    je L_f139_b12999
L_f139_b12998:
    movq %r10, %rbx
    jmp L_f139_b13001
L_f139_b12999:
    jmp L_f139_b12975
.p2align 5
L_f139_b13001:
    testq %rbx, %rbx
    jbe L_f139_b13020
L_f139_b13002:
    movq (%r12), %r8
    movq %r13, %r9
    addq %rbx, %r9
    subq $1, %r9
    movzbq (%r8,%r9,1), %r9
    cmpq $65, %r9
    setae %al
    movzbq %al, %r11
    xorl %r8d, %r8d
    testq %r11, %r11
    je L_f139_b13002_else
    jmp L_f139_b13004
L_f139_b13002_else:
    movq %r8, %rdi
    jmp L_f139_b13005
L_f139_b13004:
    cmpq $90, %r9
    setbe %al
    movzbq %al, %r11
    movq %r11, %rdi
L_f139_b13005:
    movl $1, %r8d
    testq %rdi, %rdi
    je L_f139_b13006
    movq %r8, %r11
    jmp L_f139_b13007
L_f139_b13006:
    cmpq $97, %r9
    setae %al
    movzbq %al, %rdi
    xorl %r8d, %r8d
    testq %rdi, %rdi
    je L_f139_b13006_else
    jmp L_f139_b13008
L_f139_b13006_else:
    movq %r8, %r11
    jmp L_f139_b13009
.p2align 5
L_f139_b13007:
    movl $1, %edi
    testq %r11, %r11
    je L_f139_b13010
    movq %rdi, %r8
    jmp L_f139_b13011
L_f139_b13008:
    cmpq $122, %r9
    setbe %al
    movzbq %al, %rsi
    movq %rsi, %r11
L_f139_b13009:
    jmp L_f139_b13007
L_f139_b13010:
    cmpq $48, %r9
    setae %al
    movzbq %al, %rdi
    xorl %r11d, %r11d
    testq %rdi, %rdi
    je L_f139_b13010_else
    jmp L_f139_b13012
L_f139_b13010_else:
    movq %r11, %r8
    jmp L_f139_b13013
.p2align 5
L_f139_b13011:
    movl $1, %edi
    testq %r8, %r8
    je L_f139_b13014
    movq %rdi, %r11
    jmp L_f139_b13015
L_f139_b13012:
    cmpq $57, %r9
    setbe %al
    movzbq %al, %rsi
    movq %rsi, %r8
L_f139_b13013:
    jmp L_f139_b13011
L_f139_b13014:
    cmpq $95, %r9
    sete %al
    movzbq %al, %rdi
    movq %rdi, %r11
L_f139_b13015:
    testq %r11, %r11
    je L_f139_b13017
L_f139_b13016:
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f139_b13019
L_f139_b13017:
    xorl %r8d, %r8d
    movq %r8, %r9
L_f139_b13019:
    testq %r9, %r9
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f139_b13022
    jmp L_f139_b13021
.p2align 5
L_f139_b13020:
    leaq 1(%r10), %r9
    movq %r9, %r14
    jmp L_f139_b13024
L_f139_b13021:
    jmp L_f139_b13020
L_f139_b13022:
    subq $1, %rbx
    jmp L_f139_b13001
.p2align 5
L_f139_b13024:
    cmpq %r15, %r14
    jae L_f139_b13026
L_f139_b13025:
    movq (%r12), %r8
    movq %r13, %r9
    addq %r14, %r9
    movzbq (%r8,%r9,1), %r10
    movq %r10, %rdi
    call won_is_ident_byte
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f139_b13028
    jmp L_f139_b13027
.p2align 5
L_f139_b13026:
    leaq -232(%rbp), %rax
    movq %rax, -512(%rbp)
    movq (%r12), %r8
    movq %r13, %r9
    addq %rbx, %r9
    movq %r8, %r10
    addq %r9, %r10
    movq %r14, %r11
    subq %rbx, %r11
    movq -512(%rbp), %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq -288(%rbp), %rdi
    movq -512(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f139_b13027:
    jmp L_f139_b13026
L_f139_b13028:
    addq $1, %r14
    jmp L_f139_b13024
L_f139_b12929:
    leaq -112(%rbp), %r10
    movq -288(%rbp), %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_decl_name
.p2align 4
won_lsp_decl_name:
    pushq %rbp
    movq %rsp, %rbp
    subq $592, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r12
L_f140_b13300:
    leaq -72(%rbp), %r8
    leaq L_str_507(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -296(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -296(%rbp), %r8
    movq 8(%r8), %r10
    movq 8(%r12), %r8
    cmpq %r8, %r10
    jbe L_f140_b13303
L_f140_b13302:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f140_b13313
L_f140_b13303:
    movq (%r12), %r11
    movq -296(%rbp), %r13
    cmpq %r10, %r10
    je L_f140_b13307
L_f140_b13306:
    xorl %r8d, %r8d
    movq %r8, %rdi
    jmp L_f140_b13312
L_f140_b13307:
    testq %r10, %r10
    jne L_f140_b13310
L_f140_b13309:
    movl $1, %r8d
    movq %r8, %rdi
L_f140_b13312:
    movq %rdi, %r9
L_f140_b13313:
    testq %r9, %r9
    je L_f140_b13315
L_f140_b13314:
    movl $7, %r8d
    movq %r8, %r13
    jmp L_f140_b13329
L_f140_b13315:
    leaq -88(%rbp), %r8
    leaq L_str_508(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $3, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -360(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -360(%rbp), %r8
    movq 8(%r8), %r10
    movq 8(%r12), %r8
    cmpq %r8, %r10
    jbe L_f140_b13318
L_f140_b13317:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f140_b13328
L_f140_b13318:
    movq (%r12), %r11
    movq -360(%rbp), %r14
    cmpq %r10, %r10
    je L_f140_b13322
L_f140_b13321:
    xorl %r8d, %r8d
    movq %r8, %rdi
    jmp L_f140_b13327
L_f140_b13322:
    testq %r10, %r10
    jne L_f140_b13325
L_f140_b13324:
    movl $1, %r8d
    movq %r8, %rdi
L_f140_b13327:
    movq %rdi, %r9
L_f140_b13328:
    testq %r9, %r9
    je L_f140_b13331
    jmp L_f140_b13330
.p2align 5
L_f140_b13329:
    movq %r13, %r14
    jmp L_f140_b13390
L_f140_b13330:
    movl $3, %r8d
    movq %r8, %r13
    jmp L_f140_b13345
L_f140_b13331:
    leaq -104(%rbp), %r8
    leaq L_str_509(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $11, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -424(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -424(%rbp), %r8
    movq 8(%r8), %r10
    movq 8(%r12), %r8
    cmpq %r8, %r10
    jbe L_f140_b13334
L_f140_b13333:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f140_b13344
L_f140_b13334:
    movq (%r12), %r11
    movq -424(%rbp), %r15
    cmpq %r10, %r10
    je L_f140_b13338
L_f140_b13337:
    xorl %r8d, %r8d
    movq %r8, %rdi
    jmp L_f140_b13343
L_f140_b13338:
    testq %r10, %r10
    jne L_f140_b13341
L_f140_b13340:
    movl $1, %r8d
    movq %r8, %rdi
L_f140_b13343:
    movq %rdi, %r9
L_f140_b13344:
    testq %r9, %r9
    je L_f140_b13347
    jmp L_f140_b13346
.p2align 5
L_f140_b13345:
    jmp L_f140_b13329
L_f140_b13346:
    movl $11, %r8d
    movq %r8, %r13
    jmp L_f140_b13361
L_f140_b13347:
    leaq -120(%rbp), %r8
    leaq L_str_510(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $7, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -488(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -488(%rbp), %r8
    movq 8(%r8), %r10
    movq 8(%r12), %r8
    cmpq %r8, %r10
    jbe L_f140_b13350
L_f140_b13349:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f140_b13360
L_f140_b13350:
    movq (%r12), %r11
    movq -488(%rbp), %r15
    cmpq %r10, %r10
    je L_f140_b13354
L_f140_b13353:
    xorl %r8d, %r8d
    movq %r8, %rdi
    jmp L_f140_b13359
L_f140_b13354:
    testq %r10, %r10
    jne L_f140_b13357
L_f140_b13356:
    movl $1, %r8d
    movq %r8, %rdi
L_f140_b13359:
    movq %rdi, %r9
L_f140_b13360:
    testq %r9, %r9
    je L_f140_b13363
    jmp L_f140_b13362
.p2align 5
L_f140_b13361:
    jmp L_f140_b13345
L_f140_b13362:
    movl $7, %r8d
    movq %r8, %r13
    jmp L_f140_b13377
L_f140_b13363:
    leaq -136(%rbp), %r8
    leaq L_str_511(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $9, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -552(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -552(%rbp), %r8
    movq 8(%r8), %r10
    movq 8(%r12), %r8
    cmpq %r8, %r10
    jbe L_f140_b13366
L_f140_b13365:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f140_b13376
L_f140_b13366:
    movq (%r12), %r11
    movq -552(%rbp), %r15
    cmpq %r10, %r10
    je L_f140_b13370
L_f140_b13369:
    xorl %r8d, %r8d
    movq %r8, %rdi
    jmp L_f140_b13375
L_f140_b13370:
    testq %r10, %r10
    jne L_f140_b13373
L_f140_b13372:
    movl $1, %r8d
    movq %r8, %rdi
L_f140_b13375:
    movq %rdi, %r9
L_f140_b13376:
    testq %r9, %r9
    je L_f140_b13379
    jmp L_f140_b13378
.p2align 5
L_f140_b13377:
    jmp L_f140_b13361
L_f140_b13378:
    movl $9, %r8d
    movq %r8, %r13
.p2align 5
L_f140_b13380:
    jmp L_f140_b13377
L_f140_b13381:
    movl $5, %r8d
    movq %r8, %r13
.p2align 5
L_f140_b13383:
    jmp L_f140_b13380
L_f140_b13384:
    movl $10, %r8d
    movq %r8, %r13
.p2align 5
L_f140_b13386:
    jmp L_f140_b13383
L_f140_b13387:
    movl $6, %r13d
    jmp L_f140_b13386
.p2align 5
L_f140_b13390:
    movq 8(%r12), %r8
    cmpq %r8, %r14
    jb L_f140_b13391
.p2align 5
L_f140_b13392:
    cmpq %r13, %r14
    ja L_f140_b13397
    jmp L_f140_b13396
L_f140_b13393:
    jmp L_f140_b13392
L_f140_b13394:
    addq $1, %r14
    jmp L_f140_b13390
L_f140_b13310:
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %rdi
    jmp L_f140_b13312
L_f140_b13325:
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %rdi
    jmp L_f140_b13327
L_f140_b13341:
    movq %r11, %rdi
    movq %r15, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %rdi
    jmp L_f140_b13343
L_f140_b13357:
    movq %r11, %rdi
    movq %r15, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %rdi
    jmp L_f140_b13359
L_f140_b13373:
    movq %r11, %rdi
    movq %r15, %rsi
    movq %r10, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r11
    movq %r11, %rdi
    jmp L_f140_b13375
L_f140_b13379:
    leaq -152(%rbp), %r10
    leaq L_str_512(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    jne L_f140_b13381
L_f140_b13382:
    leaq -168(%rbp), %r10
    leaq L_str_513(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    jne L_f140_b13384
L_f140_b13385:
    leaq -184(%rbp), %r10
    leaq L_str_514(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r8
    testq %r8, %r8
    jne L_f140_b13387
L_f140_b13388:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %r9
    movq $0, (%r9)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f140_b13391:
    movq (%r12), %r8
    movzbq (%r8,%r14,1), %r10
    movq %r10, %rdi
    call won_is_ident_byte
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f140_b13394
    jmp L_f140_b13393
L_f140_b13396:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %r9
    movq $0, (%r9)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f140_b13397:
    leaq -272(%rbp), %r15
    movq (%r12), %r8
    movq %r8, %r10
    addq %r13, %r10
    movq %r14, %r11
    subq %r13, %r11
    movq %r15, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    movq %rbx, %rdi
    movq %r15, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_find_decl_line
.p2align 4
won_lsp_find_decl_line:
    pushq %rbp
    movq %rsp, %rbp
    subq $768, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, -696(%rbp)
    movq %rdx, -688(%rbp)
L_f141_b13770:
    movq -696(%rbp), %rax
    movq 8(%rax), %r8
    testq %r8, %r8
    je L_f141_b13771
L_f141_b13772:
    xorl %r8d, %r8d
    xorl %r9d, %r9d
    movq %r8, %r14
    movq %r9, -720(%rbp)
.p2align 5
L_f141_b13774:
    movq 8(%rbx), %r8
    cmpq %r8, %r14
    jae L_f141_b13776
L_f141_b13775:
    movq %r14, %r13
.p2align 5
L_f141_b13777:
    movq 8(%rbx), %r9
    cmpq %r9, %r13
    jae L_f141_b13779
L_f141_b13778:
    movq (%rbx), %r9
    movzbq (%r9,%r13,1), %r10
    cmpq $10, %r10
    jne L_f141_b13815
    jmp L_f141_b13814
.p2align 5
L_f141_b13779:
    leaq -120(%rbp), %rax
    movq %rax, -712(%rbp)
    movq (%rbx), %r9
    movq %r9, %rax
    addq %r14, %rax
    movq %rax, -704(%rbp)
    movq %r13, %r12
    subq %r14, %r12
    leaq -376(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -400(%rbp), %r15
    movq %r15, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f141_b13783
L_f141_b13782:
    xorl %r9d, %r9d
    movq %r9, %r10
    jmp L_f141_b13788
L_f141_b13783:
    testq %r12, %r12
    ja L_f141_b13785
L_f141_b13786:
L_f141_b13787:
    movq (%r15), %r9
    movq 8(%r15), %r11
    movb $0, (%r9,%r11,1)
    movl $1, %r9d
    movq %r9, %r10
L_f141_b13788:
    leaq -400(%rbp), %r9
    movq -712(%rbp), %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -144(%rbp), %r9
    movq %r9, %rdi
    movq -712(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -176(%rbp), %r12
    leaq -144(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -200(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -232(%rbp), %r12
    leaq -200(%rbp), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    call won_lsp_decl_name
    leaq -256(%rbp), %r9
    movq %r9, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -288(%rbp), %rax
    movq %rax, -744(%rbp)
    movq -696(%rbp), %rax
    movq (%rax), %rax
    movq %rax, -736(%rbp)
    movq -696(%rbp), %rax
    movq 8(%rax), %r15
    leaq -496(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -520(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -520(%rbp), %r12
    movq %r12, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    je L_f141_b13800
L_f141_b13799:
    xorl %r9d, %r9d
    movq %r9, %r10
    jmp L_f141_b13805
L_f141_b13800:
    testq %r15, %r15
    ja L_f141_b13802
L_f141_b13803:
L_f141_b13804:
    movq (%r12), %r9
    movq 8(%r12), %r11
    movb $0, (%r9,%r11,1)
    movl $1, %r9d
    movq %r9, %r10
L_f141_b13805:
    leaq -520(%rbp), %r9
    movq -744(%rbp), %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -312(%rbp), %r9
    movq %r9, %rdi
    movq -744(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -256(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    seta %al
    movzbq %al, %r11
    xorl %r9d, %r9d
    testq %r11, %r11
    je L_f141_b13805_else
    jmp L_f141_b13817
L_f141_b13805_else:
    movq %r9, %r8
    jmp L_f141_b13828
L_f141_b13814:
    jmp L_f141_b13779
L_f141_b13815:
    addq $1, %r13
    jmp L_f141_b13777
L_f141_b13817:
    leaq -256(%rbp), %r9
    leaq -312(%rbp), %r10
    leaq 8(%r10), %rdi
    movq (%r10), %r11
    movq (%rdi), %r10
    leaq -336(%rbp), %r12
    movq %r11, (%r12)
    movq %r10, 8(%r12)
    leaq -600(%rbp), %r10
    movq %r10, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq (%r9), %r10
    movq 8(%r9), %r11
    movq -600(%rbp), %r12
    leaq -600(%rbp), %r9
    movq 8(%r9), %rdi
    cmpq %rdi, %r11
    je L_f141_b13821
L_f141_b13820:
    xorl %r9d, %r9d
    movq %r9, %rdi
    jmp L_f141_b13826
L_f141_b13821:
    testq %r11, %r11
    jne L_f141_b13824
L_f141_b13823:
    movl $1, %r9d
    movq %r9, %rdi
L_f141_b13826:
    movq %rdi, %r8
L_f141_b13828:
    testq %r8, %r8
    je L_f141_b13843
L_f141_b13829:
    movl $8, %r8d
    movq -688(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    movq -688(%rbp), %rax
    movq 16(%rax), %r8
    testq %r8, %r8
    jbe L_f141_b13832
L_f141_b13831:
    movq -688(%rbp), %rax
    movq (%rax), %r8
    movb $0, (%r8)
    jmp L_f141_b13833
L_f141_b13832:
L_f141_b13833:
    movq -200(%rbp), %r12
    leaq -200(%rbp), %r8
    movq 8(%r8), %r15
    movq -688(%rbp), %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f141_b13837
L_f141_b13836:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f141_b13842
L_f141_b13837:
    testq %r15, %r15
    ja L_f141_b13839
L_f141_b13840:
L_f141_b13841:
    movq -688(%rbp), %rax
    movq (%rax), %r8
    movq -688(%rbp), %rax
    movq 8(%rax), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f141_b13842:
    leaq -312(%rbp), %rax
    movq %rax, -760(%rbp)
    movq -760(%rbp), %rax
    movq 16(%rax), %r8
    testq %r8, %r8
    jbe L_f141_b13848
    jmp L_f141_b13847
L_f141_b13843:
L_f141_b13844:
    movq -720(%rbp), %rax
    addq $1, %rax
    movq %rax, %r15
    leaq 1(%r13), %r12
    jmp L_f141_b13858
L_f141_b13848:
L_f141_b13849:
L_f141_b13850:
L_f141_b13851:
L_f141_b13852:
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f141_b13853:
L_f141_b13854:
    leaq -200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f141_b13855:
L_f141_b13856:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f141_b13857
L_f141_b13858:
    leaq -312(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f141_b13859:
L_f141_b13860:
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f141_b13861:
L_f141_b13862:
    leaq -200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f141_b13863:
L_f141_b13864:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f141_b13865:
    movq %r12, %r14
    movq %r15, -720(%rbp)
    jmp L_f141_b13774
L_f141_b13771:
    movq $-1, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f141_b13776:
    movq $-1, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f141_b13785:
    movq (%r15), %r9
    movq 8(%r15), %r11
    movq %r9, %rax
    addq %r11, %rax
    movq %rax, -728(%rbp)
    movq -728(%rbp), %rdi
    movq -704(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r9
    movq 8(%r15), %r9
    addq %r12, %r9
    movq %r9, 8(%r15)
    jmp L_f141_b13787
L_f141_b13802:
    movq (%r12), %r9
    movq 8(%r12), %r11
    movq %r9, %rax
    addq %r11, %rax
    movq %rax, -752(%rbp)
    movq -752(%rbp), %rdi
    movq -736(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r9
    movq 8(%r12), %r9
    addq %r15, %r9
    movq %r9, 8(%r12)
    jmp L_f141_b13804
L_f141_b13824:
    movq %r10, %rdi
    movq %r12, %rsi
    movq %r11, %rdx
    xorl %eax, %eax
    call won_rt_memcmp
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r11
    movq %r11, %rdi
    jmp L_f141_b13826
L_f141_b13839:
    movq -688(%rbp), %rax
    movq (%rax), %r8
    movq -688(%rbp), %rax
    movq 8(%rax), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq -688(%rbp), %rax
    movq 8(%rax), %r8
    addq %r15, %r8
    movq -688(%rbp), %rax
    movq %r8, 8(%rax)
    jmp L_f141_b13841
L_f141_b13847:
    movq -760(%rbp), %rax
    movq (%rax), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq -760(%rbp), %rax
    movq $0, (%rax)
    movl $8, %r8d
    movq -760(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    movl $16, %r8d
    movq -760(%rbp), %r9
    addq %r8, %r9
    movq $0, (%r9)
    jmp L_f141_b13849
L_f141_b13857:
    movq -720(%rbp), %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_emit_hover
.p2align 4
won_lsp_emit_hover:
    pushq %rbp
    movq %rsp, %rbp
    subq $1264, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1136(%rbp)
    movq %rsi, %r12
    movq %rdx, -1232(%rbp)
    movq %rcx, -1128(%rbp)
L_f142_b14212:
    leaq -96(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -120(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -120(%rbp), %r15
    movq %r15, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f142_b14215
L_f142_b14214:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f142_b14217
L_f142_b14215:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%r15), %r8
    addq $1, %r8
    movq %r8, 8(%r15)
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f142_b14217:
    leaq -120(%rbp), %r14
    leaq -144(%rbp), %r8
    leaq L_str_515(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $21, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -664(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -664(%rbp), %r15
    leaq -664(%rbp), %r8
    movq 8(%r8), %rbx
    movq %r14, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f142_b14221
L_f142_b14220:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f142_b14226
L_f142_b14221:
    testq %rbx, %rbx
    ja L_f142_b14223
L_f142_b14224:
L_f142_b14225:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f142_b14226:
    leaq -120(%rbp), %rbx
    movq %rbx, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f142_b14230
L_f142_b14229:
    xorl %r8d, %r8d
    movq %r8, %r9
L_f142_b14232:
    movq $0, -1184(%rbp)
    leaq -176(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -200(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r14d
    leaq -232(%rbp), %rax
    movq %rax, -1160(%rbp)
    movq (%r12), %rax
    movq %rax, -1144(%rbp)
    movq 8(%r12), %r12
    leaq -768(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -792(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -792(%rbp), %r15
    movq %r15, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f142_b14236
L_f142_b14235:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f142_b14241
L_f142_b14236:
    testq %r12, %r12
    ja L_f142_b14238
L_f142_b14239:
L_f142_b14240:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f142_b14241:
    leaq -792(%rbp), %r8
    movq -1160(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -256(%rbp), %r8
    movq %r8, %rdi
    movq -1160(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -256(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f142_b14241_else
    jmp L_f142_b14250
L_f142_b14241_else:
    movq %r8, %r9
L_f142_b14253:
    xorl %r8d, %r8d
    testq %r9, %r9
    je L_f142_b14253_else
    jmp L_f142_b14254
L_f142_b14253_else:
    movq %r8, %r10
    jmp L_f142_b14255
L_f142_b14254:
    movq -1232(%rbp), %rax
    testq %rax, %rax
    setge %al
    movzbq %al, %r9
    movq %r9, %r10
L_f142_b14255:
    testq %r10, %r10
    je L_f142_b14286
    jmp L_f142_b14256
L_f142_b14258:
    movq $0, (%r12)
    leaq 8(%r12), %r9
    movq $0, (%r9)
    leaq 16(%r12), %r9
    movq $0, (%r9)
    jmp L_f142_b14285
L_f142_b14263:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f142_b14269
L_f142_b14264:
    testq %rbx, %rbx
    ja L_f142_b14266
L_f142_b14267:
L_f142_b14268:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f142_b14269:
    leaq -1056(%rbp), %r8
    movq -1176(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -984(%rbp), %r8
    movq %r8, %rdi
    movq -1176(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq -1192(%rbp), %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    leaq -984(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f142_b14284:
L_f142_b14285:
    leaq -344(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -376(%rbp), %rbx
    leaq -344(%rbp), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movq -1232(%rbp), %rdx
    movq -1128(%rbp), %rcx
    call won_lsp_ident_at
    leaq -400(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -400(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f142_b14289
    jmp L_f142_b14288
L_f142_b14286:
    movq -1184(%rbp), %r8
    movq %r14, -1200(%rbp)
.p2align 5
L_f142_b14287:
    testq %r8, %r8
    je L_f142_b14318
    jmp L_f142_b14317
L_f142_b14289:
    movq -1184(%rbp), %r12
.p2align 5
L_f142_b14290:
    testq %r12, %r12
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f142_b14295
    jmp L_f142_b14294
L_f142_b14291:
    movl $1, %r9d
    movq %r9, %r12
    jmp L_f142_b14293
L_f142_b14292:
    movq -1184(%rbp), %r12
L_f142_b14293:
    jmp L_f142_b14290
L_f142_b14294:
    xorl %r9d, %r9d
    xorl %r10d, %r10d
    movq %r9, %r15
    movq %r10, %rbx
    jmp L_f142_b14297
L_f142_b14295:
    movq %r12, -1208(%rbp)
    movq %r14, -1216(%rbp)
.p2align 5
L_f142_b14296:
    jmp L_f142_b14313
.p2align 5
L_f142_b14297:
    leaq -344(%rbp), %r11
    movq 8(%r11), %rdi
    cmpq %rdi, %r15
    setb %al
    movzbq %al, %r11
    testq %r11, %r11
    je L_f142_b14297_else
    jmp L_f142_b14298
L_f142_b14297_else:
    movq %r12, %r9
    movq %r14, %r10
    jmp L_f142_b14299
L_f142_b14298:
    movq %r15, %r13
    jmp L_f142_b14300
.p2align 5
L_f142_b14299:
    movq %r9, -1208(%rbp)
    movq %r10, -1216(%rbp)
    jmp L_f142_b14296
.p2align 5
L_f142_b14300:
    leaq -344(%rbp), %r11
    movq 8(%r11), %rdi
    cmpq %rdi, %r13
    jae L_f142_b14302
L_f142_b14301:
    movq -344(%rbp), %rdi
    movzbq (%rdi,%r13,1), %r11
    cmpq $10, %r11
    jne L_f142_b14304
    jmp L_f142_b14303
.p2align 5
L_f142_b14302:
    cmpq -1232(%rbp), %rbx
    jne L_f142_b14307
    jmp L_f142_b14306
L_f142_b14303:
    jmp L_f142_b14302
L_f142_b14304:
L_f142_b14305:
    addq $1, %r13
    jmp L_f142_b14300
L_f142_b14307:
L_f142_b14308:
    addq $1, %rbx
    leaq 1(%r13), %r15
    jmp L_f142_b14297
L_f142_b14309:
    leaq -200(%rbp), %r11
    movq %r11, %rdi
    call won_String__drop
L_f142_b14310:
    leaq -200(%rbp), %r11
    movq %r11, %rdi
    movq -1224(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1256(%rbp)
    leaq -200(%rbp), %r11
    movq 8(%r11), %rdi
    testq %rdi, %rdi
    seta %al
    movzbq %al, %rax
    movq %rax, -1264(%rbp)
L_f142_b14311:
    leaq -496(%rbp), %r11
    movq %r11, %rdi
    call won_String__drop
L_f142_b14312:
    movq -1264(%rbp), %r9
    movq -1256(%rbp), %r10
    jmp L_f142_b14299
L_f142_b14313:
    leaq -400(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f142_b14314:
L_f142_b14315:
    leaq -344(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f142_b14316:
    movq -1208(%rbp), %r8
    movq -1216(%rbp), %rax
    movq %rax, -1200(%rbp)
    jmp L_f142_b14287
L_f142_b14317:
    leaq -120(%rbp), %r10
    leaq -544(%rbp), %r11
    leaq L_str_516(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -120(%rbp), %r10
    leaq -560(%rbp), %r11
    leaq L_str_517(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -120(%rbp), %r10
    leaq -576(%rbp), %r11
    leaq L_str_518(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $35, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -120(%rbp), %r10
    leaq -200(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -120(%rbp), %r10
    leaq -592(%rbp), %r11
    leaq L_str_519(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    jmp L_f142_b14319
L_f142_b14318:
    leaq -120(%rbp), %r10
    leaq -608(%rbp), %r11
    leaq L_str_520(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
L_f142_b14319:
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -120(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -624(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
L_f142_b14320:
    leaq -256(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f142_b14321:
    movq -1200(%rbp), %rax
    testq %rax, %rax
    jne L_f142_b14322
L_f142_b14323:
L_f142_b14324:
    leaq -120(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f142_b14325
L_f142_b14223:
    movq (%r14), %r8
    movq 8(%r14), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r15, %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r14), %r8
    addq %rbx, %r8
    movq %r8, 8(%r14)
    jmp L_f142_b14225
L_f142_b14230:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq 16(%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r14
    subq %r10, %r14
    movq -1136(%rbp), %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_i64_to_str
    movq %rax, %r8
    movq 8(%rbx), %r10
    addq %r8, %r10
    movq %r10, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f142_b14232
L_f142_b14238:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1144(%rbp), %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r12, %r8
    movq %r8, 8(%r15)
    jmp L_f142_b14240
L_f142_b14250:
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r10
    movq (%r11), %r8
    leaq -280(%rbp), %r11
    movq %r10, (%r11)
    movq %r8, 8(%r11)
    leaq -864(%rbp), %r8
    movq %r8, %rdi
    movq %r11, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -864(%rbp), %r10
    leaq -864(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_fs_is_file
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f142_b14253
L_f142_b14256:
    leaq -304(%rbp), %r12
    leaq -256(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -320(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -888(%rbp), %r8
    movq %r8, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -896(%rbp), %r8
    movq $0, (%r8)
    movq -888(%rbp), %r10
    leaq -888(%rbp), %r8
    movq 8(%r8), %r11
    leaq -896(%rbp), %rax
    movq %rax, -1168(%rbp)
    movq %r10, %rdi
    movq %r11, %rsi
    movq -1168(%rbp), %rdx
    xorl %eax, %eax
    call won_rt_file_read
    movq %rax, -1192(%rbp)
    movq -1192(%rbp), %rax
    testq %rax, %rax
    je L_f142_b14258
L_f142_b14259:
    leaq -960(%rbp), %rax
    movq %rax, -1176(%rbp)
    movq -896(%rbp), %rbx
    leaq -1032(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1056(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1056(%rbp), %r15
    movq %r15, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f142_b14264
    jmp L_f142_b14263
L_f142_b14266:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1192(%rbp), %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %rbx, %r8
    movq %r8, 8(%r15)
    jmp L_f142_b14268
L_f142_b14288:
    leaq -344(%rbp), %r10
    leaq -400(%rbp), %r11
    leaq -200(%rbp), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    call won_lsp_find_decl_line
    movq %rax, %r9
    testq %r9, %r9
    jl L_f142_b14292
    jmp L_f142_b14291
L_f142_b14306:
    leaq -472(%rbp), %rax
    movq %rax, -1240(%rbp)
    movq -344(%rbp), %rdi
    movq %rdi, %r11
    addq %r15, %r11
    movq %r13, %rax
    subq %r15, %rax
    movq %rax, -1248(%rbp)
    movq -1240(%rbp), %rdi
    movq %r11, %rsi
    movq -1248(%rbp), %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -496(%rbp), %r11
    movq %r11, %rdi
    movq -1240(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -528(%rbp), %rax
    movq %rax, -1224(%rbp)
    leaq -496(%rbp), %r11
    movq -1224(%rbp), %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_trim
    jmp L_f142_b14309
L_f142_b14322:
    leaq -200(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f142_b14323
L_f142_b14325:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_emit_definition
.p2align 4
won_lsp_emit_definition:
    pushq %rbp
    movq %rsp, %rbp
    subq $1376, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, -1312(%rbp)
    movq %rsi, -1296(%rbp)
    movq %rdx, %r13
    movq %rcx, -1360(%rbp)
    movq %r8, -1304(%rbp)
L_f143_b14677:
    leaq -104(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -128(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -128(%rbp), %r12
    movq %r12, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f143_b14680
L_f143_b14679:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f143_b14682
L_f143_b14680:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%r12), %r8
    addq $1, %r8
    movq %r8, 8(%r12)
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f143_b14682:
    leaq -128(%rbp), %r12
    leaq -152(%rbp), %r8
    leaq L_str_521(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $21, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -832(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -832(%rbp), %r15
    leaq -832(%rbp), %r8
    movq 8(%r8), %rbx
    movq %r12, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f143_b14686
L_f143_b14685:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f143_b14691
L_f143_b14686:
    testq %rbx, %rbx
    ja L_f143_b14688
L_f143_b14689:
L_f143_b14690:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f143_b14691:
    leaq -128(%rbp), %rbx
    movq %rbx, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f143_b14695
L_f143_b14694:
    xorl %r8d, %r8d
    movq %r8, %r9
L_f143_b14697:
    movq $-1, -1328(%rbp)
    leaq -184(%rbp), %r12
    movq (%r13), %rax
    movq %rax, -1320(%rbp)
    movq 8(%r13), %r15
    leaq -936(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -960(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -960(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f143_b14701
L_f143_b14700:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f143_b14706
L_f143_b14701:
    testq %r15, %r15
    ja L_f143_b14703
L_f143_b14704:
L_f143_b14705:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f143_b14706:
    leaq -960(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -208(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -208(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f143_b14706_else
    jmp L_f143_b14715
L_f143_b14706_else:
    movq %r8, %r9
L_f143_b14718:
    testq %r9, %r9
    je L_f143_b14749
    jmp L_f143_b14719
L_f143_b14721:
    movq $0, (%r12)
    leaq 8(%r12), %r9
    movq $0, (%r9)
    leaq 16(%r12), %r9
    movq $0, (%r9)
    jmp L_f143_b14748
L_f143_b14726:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f143_b14732
L_f143_b14727:
    testq %rbx, %rbx
    ja L_f143_b14729
L_f143_b14730:
L_f143_b14731:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f143_b14732:
    leaq -1224(%rbp), %r8
    movq -1336(%rbp), %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f143_b14739:
L_f143_b14740:
    leaq -1152(%rbp), %r8
    movq %r8, %rdi
    movq -1336(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r15, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    leaq -1152(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f143_b14747:
L_f143_b14748:
    leaq -296(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -328(%rbp), %rbx
    leaq -296(%rbp), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movq -1360(%rbp), %rdx
    movq -1304(%rbp), %rcx
    call won_lsp_ident_at
    leaq -352(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -384(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -408(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -352(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f143_b14752
    jmp L_f143_b14751
L_f143_b14749:
    movq -1328(%rbp), %rax
    movq %rax, -1352(%rbp)
.p2align 5
L_f143_b14750:
    movq -1352(%rbp), %rax
    testq %rax, %rax
    jl L_f143_b14786
    jmp L_f143_b14785
L_f143_b14752:
    movq -1328(%rbp), %r9
L_f143_b14753:
    testq %r9, %r9
    jge L_f143_b14755
L_f143_b14754:
    xorl %r8d, %r8d
    xorl %r10d, %r10d
    movq %r9, %r12
    movq %r8, %r13
    movq %r10, %r15
    jmp L_f143_b14757
L_f143_b14755:
    movq %r9, -1344(%rbp)
.p2align 5
L_f143_b14756:
    jmp L_f143_b14779
.p2align 5
L_f143_b14757:
    leaq -296(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r13
    jae L_f143_b14759
L_f143_b14758:
    movq %r13, %rbx
    jmp L_f143_b14760
L_f143_b14759:
    movq %r12, -1344(%rbp)
    jmp L_f143_b14756
.p2align 5
L_f143_b14760:
    leaq -296(%rbp), %r9
    movq 8(%r9), %r10
    cmpq %r10, %rbx
    jae L_f143_b14762
L_f143_b14761:
    movq -296(%rbp), %r10
    movzbq (%r10,%rbx,1), %r9
    cmpq $10, %r9
    jne L_f143_b14764
    jmp L_f143_b14763
.p2align 5
L_f143_b14762:
    leaq -472(%rbp), %r14
    movq -296(%rbp), %r10
    addq %r13, %r10
    movq %rbx, %r11
    subq %r13, %r11
    movq %r14, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -496(%rbp), %r9
    movq %r9, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -528(%rbp), %r14
    leaq -496(%rbp), %r10
    movq %r14, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -552(%rbp), %r9
    movq %r9, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -584(%rbp), %r14
    leaq -552(%rbp), %r10
    movq %r14, %rdi
    movq %r10, %rsi
    call won_lsp_decl_name
    leaq -608(%rbp), %r9
    movq %r9, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -616(%rbp)
    leaq -608(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    seta %al
    movzbq %al, %r11
    xorl %r9d, %r9d
    testq %r11, %r11
    je L_f143_b14762_else
    jmp L_f143_b14766
L_f143_b14762_else:
    movq %r9, %r8
    jmp L_f143_b14767
L_f143_b14763:
    jmp L_f143_b14762
L_f143_b14764:
L_f143_b14765:
    addq $1, %rbx
    jmp L_f143_b14760
L_f143_b14766:
    testq %r12, %r12
    setl %al
    movzbq %al, %r10
    movl $1, %r9d
    testq %r10, %r10
    je L_f143_b14768
    movq %r9, %r8
    jmp L_f143_b14769
.p2align 5
L_f143_b14767:
    testq %r8, %r8
    je L_f143_b14771
    jmp L_f143_b14770
L_f143_b14768:
    cmpq -1360(%rbp), %r15
    sete %al
    movzbq %al, %r9
    movq %r9, %r8
L_f143_b14769:
    jmp L_f143_b14767
L_f143_b14770:
    movq %r15, %r14
    jmp L_f143_b14772
L_f143_b14771:
    movq %r12, %r14
L_f143_b14772:
    movq %r15, %rax
    addq $1, %rax
    movq %rax, -1368(%rbp)
    movq %rbx, %rax
    addq $1, %rax
    movq %rax, -1376(%rbp)
    movq -616(%rbp), %r8
    testq %r8, %r8
    jne L_f143_b14773
L_f143_b14774:
L_f143_b14775:
    leaq -552(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f143_b14776:
L_f143_b14777:
    leaq -496(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f143_b14778:
    movq %r14, %r12
    movq -1376(%rbp), %r13
    movq -1368(%rbp), %r15
    jmp L_f143_b14757
L_f143_b14779:
    leaq -408(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f143_b14780:
L_f143_b14781:
    leaq -352(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f143_b14782:
L_f143_b14783:
    leaq -296(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f143_b14784:
    movq -1344(%rbp), %rax
    movq %rax, -1352(%rbp)
    jmp L_f143_b14750
L_f143_b14785:
    leaq -128(%rbp), %r10
    leaq -632(%rbp), %r11
    leaq L_str_522(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r10
    leaq -648(%rbp), %r11
    leaq L_str_523(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movq -1296(%rbp), %rsi
    call won_json_escape_into
    leaq -128(%rbp), %r10
    leaq -664(%rbp), %r11
    leaq L_str_524(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r10
    leaq -680(%rbp), %r11
    leaq L_str_525(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r10
    leaq -696(%rbp), %r11
    leaq L_str_526(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movq -1352(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -128(%rbp), %r10
    leaq -712(%rbp), %r11
    leaq L_str_527(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r10
    leaq -728(%rbp), %r11
    leaq L_str_528(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_529(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movq -1352(%rbp), %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -128(%rbp), %r10
    leaq -760(%rbp), %r11
    leaq L_str_530(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    jmp L_f143_b14787
L_f143_b14786:
    leaq -128(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_531(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
L_f143_b14787:
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -128(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -792(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
L_f143_b14788:
    leaq -208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f143_b14789:
L_f143_b14790:
    leaq -128(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f143_b14791
L_f143_b14688:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r15, %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %rbx, %r8
    movq %r8, 8(%r12)
    jmp L_f143_b14690
L_f143_b14695:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq 16(%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r12
    subq %r10, %r12
    movq -1312(%rbp), %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_i64_to_str
    movq %rax, %r8
    movq 8(%rbx), %r10
    addq %r8, %r10
    movq %r10, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f143_b14697
L_f143_b14703:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq -1320(%rbp), %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f143_b14705
L_f143_b14715:
    leaq -208(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r10
    movq (%r11), %r8
    leaq -232(%rbp), %r11
    movq %r10, (%r11)
    movq %r8, 8(%r11)
    leaq -1032(%rbp), %r8
    movq %r8, %rdi
    movq %r11, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -1032(%rbp), %r10
    leaq -1032(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_fs_is_file
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f143_b14718
L_f143_b14719:
    leaq -256(%rbp), %r12
    leaq -208(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -272(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1056(%rbp), %r8
    movq %r8, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -1064(%rbp), %r8
    movq $0, (%r8)
    movq -1056(%rbp), %r10
    leaq -1056(%rbp), %r8
    movq 8(%r8), %r11
    leaq -1064(%rbp), %r13
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_file_read
    movq %rax, %r15
    testq %r15, %r15
    je L_f143_b14721
L_f143_b14722:
    leaq -1128(%rbp), %rax
    movq %rax, -1336(%rbp)
    movq -1064(%rbp), %rbx
    leaq -1200(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1224(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1224(%rbp), %r13
    movq %r13, %rdi
    movq %rbx, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f143_b14727
    jmp L_f143_b14726
L_f143_b14729:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r15, %rsi
    movq %rbx, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %rbx, %r8
    movq %r8, 8(%r13)
    jmp L_f143_b14731
L_f143_b14751:
    leaq -296(%rbp), %r10
    leaq -352(%rbp), %r11
    leaq -408(%rbp), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    call won_lsp_find_decl_line
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f143_b14753
L_f143_b14773:
    xorl %r8d, %r8d
    movq %r8, -616(%rbp)
    leaq -608(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f143_b14774
L_f143_b14791:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_emit_completion
.p2align 4
won_lsp_emit_completion:
    pushq %rbp
    movq %rsp, %rbp
    subq $1120, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %rbx
    movq %rsi, %r12
L_f144_b15150:
    leaq -80(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -104(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -104(%rbp), %r13
    movq %r13, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f144_b15153
L_f144_b15152:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f144_b15155
L_f144_b15153:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%r13), %r8
    addq $1, %r8
    movq %r8, 8(%r13)
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f144_b15155:
    leaq -104(%rbp), %r13
    leaq -128(%rbp), %r8
    leaq L_str_532(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $21, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -608(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -608(%rbp), %r14
    leaq -608(%rbp), %r8
    movq 8(%r8), %r15
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f144_b15159
L_f144_b15158:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f144_b15164
L_f144_b15159:
    testq %r15, %r15
    ja L_f144_b15161
L_f144_b15162:
L_f144_b15163:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f144_b15164:
    leaq -104(%rbp), %r13
    movq %r13, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f144_b15168
L_f144_b15167:
    xorl %r8d, %r8d
    movq %r8, %r9
L_f144_b15170:
    leaq -104(%rbp), %rbx
    leaq -144(%rbp), %r8
    leaq L_str_533(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $544, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -696(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -696(%rbp), %r13
    leaq -696(%rbp), %r8
    movq 8(%r8), %r14
    movq %rbx, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f144_b15174
L_f144_b15173:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f144_b15179
L_f144_b15174:
    testq %r14, %r14
    ja L_f144_b15176
L_f144_b15177:
L_f144_b15178:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f144_b15179:
    leaq -168(%rbp), %rbx
    movq (%r12), %r13
    movq 8(%r12), %r14
    leaq -768(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -792(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -792(%rbp), %r12
    movq %r12, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f144_b15184
L_f144_b15183:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f144_b15189
L_f144_b15184:
    testq %r14, %r14
    ja L_f144_b15186
L_f144_b15187:
L_f144_b15188:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f144_b15189:
    leaq -792(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -192(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -192(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    seta %al
    movzbq %al, %r10
    xorl %r8d, %r8d
    testq %r10, %r10
    je L_f144_b15189_else
    jmp L_f144_b15198
L_f144_b15189_else:
    movq %r8, %r9
L_f144_b15201:
    testq %r9, %r9
    je L_f144_b15232
    jmp L_f144_b15202
L_f144_b15204:
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %r9
    movq $0, (%r9)
    jmp L_f144_b15231
L_f144_b15209:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f144_b15215
L_f144_b15210:
L_f144_b15211:
    testq %r14, %r14
    ja L_f144_b15212
L_f144_b15213:
L_f144_b15214:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f144_b15215:
    leaq -1056(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f144_b15222:
L_f144_b15223:
    leaq -984(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    leaq -984(%rbp), %r8
    movq %rbx, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f144_b15230:
L_f144_b15231:
    leaq -280(%rbp), %r8
    movq %r8, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %r8d, %r8d
    xorl %r9d, %r9d
    movq %r8, %rbx
    movq %r9, %r12
    jmp L_f144_b15234
L_f144_b15232:
.p2align 5
L_f144_b15233:
    leaq -104(%rbp), %r10
    leaq -552(%rbp), %r11
    leaq L_str_537(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -568(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
    jmp L_f144_b15256
.p2align 5
L_f144_b15234:
    leaq -280(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %rbx
    setb %al
    movzbq %al, %r8
    xorl %r9d, %r9d
    testq %r8, %r8
    je L_f144_b15234_else
    jmp L_f144_b15237
L_f144_b15234_else:
    movq %r9, %r10
    jmp L_f144_b15238
.p2align 5
L_f144_b15235:
    movq %rbx, %r13
    jmp L_f144_b15239
.p2align 5
L_f144_b15236:
    jmp L_f144_b15254
L_f144_b15237:
    cmpq $64, %r12
    setl %al
    movzbq %al, %r9
    movq %r9, %r10
L_f144_b15238:
    testq %r10, %r10
    je L_f144_b15236
    jmp L_f144_b15235
.p2align 5
L_f144_b15239:
    leaq -280(%rbp), %r8
    movq 8(%r8), %r9
    cmpq %r9, %r13
    jae L_f144_b15241
L_f144_b15240:
    movq -280(%rbp), %r9
    movzbq (%r9,%r13,1), %r8
    cmpq $10, %r8
    jne L_f144_b15243
    jmp L_f144_b15242
.p2align 5
L_f144_b15241:
    leaq -344(%rbp), %r14
    movq -280(%rbp), %r9
    movq %r9, %r10
    addq %rbx, %r10
    movq %r13, %r11
    subq %rbx, %r11
    movq %r14, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -368(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -400(%rbp), %r14
    leaq -368(%rbp), %r10
    movq %r14, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -424(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -456(%rbp), %r14
    leaq -424(%rbp), %r10
    movq %r14, %rdi
    movq %r10, %rsi
    call won_lsp_decl_name
    leaq -480(%rbp), %r8
    movq %r8, %rdi
    movq %r14, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -480(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f144_b15246
    jmp L_f144_b15245
L_f144_b15242:
    jmp L_f144_b15241
L_f144_b15243:
L_f144_b15244:
    addq $1, %r13
    jmp L_f144_b15239
L_f144_b15246:
    movq %r12, %r14
L_f144_b15247:
    leaq 1(%r13), %r15
L_f144_b15248:
    leaq -480(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f144_b15249:
L_f144_b15250:
    leaq -424(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f144_b15251:
L_f144_b15252:
    leaq -368(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f144_b15253:
    movq %r15, %rbx
    movq %r14, %r12
    jmp L_f144_b15234
L_f144_b15254:
    leaq -280(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f144_b15255:
    jmp L_f144_b15233
L_f144_b15256:
    leaq -192(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f144_b15257:
L_f144_b15258:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f144_b15259
L_f144_b15161:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f144_b15163
L_f144_b15168:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq 16(%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r14
    subq %r10, %r14
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_i64_to_str
    movq %rax, %r8
    movq 8(%r13), %r10
    addq %r8, %r10
    movq %r10, 8(%r13)
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
    jmp L_f144_b15170
L_f144_b15176:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r14, %r8
    movq %r8, 8(%rbx)
    jmp L_f144_b15178
L_f144_b15186:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r14, %r8
    movq %r8, 8(%r12)
    jmp L_f144_b15188
L_f144_b15198:
    leaq -192(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r10
    movq (%r11), %r8
    leaq -216(%rbp), %r11
    movq %r10, (%r11)
    movq %r8, 8(%r11)
    leaq -864(%rbp), %r8
    movq %r8, %rdi
    movq %r11, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -864(%rbp), %r10
    leaq -864(%rbp), %r8
    movq 8(%r8), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_fs_is_file
    movq %rax, %r8
    movq %r8, %r9
    jmp L_f144_b15201
L_f144_b15202:
    leaq -240(%rbp), %rbx
    leaq -192(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -256(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -888(%rbp), %r8
    movq %r8, %rdi
    movq %r10, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    leaq -896(%rbp), %r8
    movq $0, (%r8)
    movq -888(%rbp), %r10
    leaq -888(%rbp), %r8
    movq 8(%r8), %r11
    leaq -896(%rbp), %r12
    movq %r10, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_file_read
    movq %rax, %r13
    testq %r13, %r13
    je L_f144_b15204
L_f144_b15205:
    leaq -960(%rbp), %r12
    movq -896(%rbp), %r14
    leaq -1032(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1056(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1056(%rbp), %r15
    movq %r15, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f144_b15210
    jmp L_f144_b15209
L_f144_b15212:
    movq (%r15), %r8
    movq 8(%r15), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r15), %r8
    addq %r14, %r8
    movq %r8, 8(%r15)
    jmp L_f144_b15214
L_f144_b15245:
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $44, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -504(%rbp), %r11
    leaq L_str_534(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -480(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -104(%rbp), %r10
    leaq -520(%rbp), %r11
    leaq L_str_535(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    leaq -424(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_escape_into
    leaq -104(%rbp), %r10
    leaq -536(%rbp), %r11
    leaq L_str_536(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -104(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq 1(%r12), %r9
    movq %r9, %r14
    jmp L_f144_b15247
L_f144_b15259:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_lsp_emit_code_action
.p2align 4
won_lsp_emit_code_action:
    pushq %rbp
    movq %rsp, %rbp
    subq $336, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %rdi, %rbx
L_f145_b15380:
    leaq -64(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -88(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -88(%rbp), %r12
    movq %r12, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f145_b15383
L_f145_b15382:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f145_b15385
L_f145_b15383:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $123, (%r8,%r10,1)
    movq 8(%r12), %r8
    addq $1, %r8
    movq %r8, 8(%r12)
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f145_b15385:
    leaq -88(%rbp), %r12
    leaq -112(%rbp), %r8
    leaq L_str_538(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $21, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -184(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -184(%rbp), %r13
    leaq -184(%rbp), %r8
    movq 8(%r8), %r14
    movq %r12, %rdi
    movq %r14, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f145_b15389
L_f145_b15388:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f145_b15394
L_f145_b15389:
    testq %r14, %r14
    jbe L_f145_b15392
L_f145_b15391:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r13, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r12), %r8
    addq %r14, %r8
    movq %r8, 8(%r12)
    jmp L_f145_b15393
L_f145_b15392:
L_f145_b15393:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f145_b15394:
    leaq -88(%rbp), %r12
    movq %r12, %rdi
    movl $32, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f145_b15398
L_f145_b15397:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f145_b15400
L_f145_b15398:
    movq (%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq 16(%r12), %r8
    movq 8(%r12), %r10
    movq %r8, %r13
    subq %r10, %r13
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_i64_to_str
    movq %rax, %r8
    movq 8(%r12), %r10
    addq %r8, %r10
    movq %r10, 8(%r12)
    movq (%r12), %r8
    movq 8(%r12), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f145_b15400:
    leaq -88(%rbp), %rbx
    leaq -128(%rbp), %r8
    leaq L_str_539(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $72, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    leaq -272(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -272(%rbp), %r12
    leaq -272(%rbp), %r8
    movq 8(%r8), %r13
    movq %rbx, %rdi
    movq %r13, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f145_b15404
L_f145_b15403:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f145_b15409
L_f145_b15404:
    testq %r13, %r13
    jbe L_f145_b15407
L_f145_b15406:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%rbx), %r8
    addq %r13, %r8
    movq %r8, 8(%rbx)
    jmp L_f145_b15408
L_f145_b15407:
L_f145_b15408:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f145_b15409:
    leaq -88(%rbp), %rbx
    movq %rbx, %rdi
    movl $1, %esi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f145_b15413
L_f145_b15412:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f145_b15415
L_f145_b15413:
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $125, (%r8,%r10,1)
    movq 8(%rbx), %r8
    addq $1, %r8
    movq %r8, 8(%rbx)
    movq (%rbx), %r8
    movq 8(%rbx), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f145_b15415:
    leaq -88(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -144(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
    leaq -88(%rbp), %rbx
    movq 16(%rbx), %r8
    testq %r8, %r8
    jbe L_f145_b15419
L_f145_b15418:
    movq (%rbx), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    movq $0, (%rbx)
    leaq 8(%rbx), %r9
    movq $0, (%r9)
    leaq 16(%rbx), %rbx
    movq $0, (%rbx)
    jmp L_f145_b15420
L_f145_b15419:
L_f145_b15420:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_lsp
.p2align 4
won_cmd_lsp:
    pushq %rbp
    movq %rsp, %rbp
    subq $1792, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
L_f146_b2777:
    leaq -64(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -88(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    leaq -120(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r8, %rbx
    movq %r9, %r12
.p2align 5
L_f146_b2778:
    movq $-1, %r8
    movq %r8, -160(%rbp)
    xorl %r8d, %r8d
    movq %r8, -168(%rbp)
    jmp L_f146_b2781
.p2align 5
L_f146_b2780:
    testq %r12, %r12
    je L_f146_b2904
    jmp L_f146_b2903
.p2align 5
L_f146_b2781:
    leaq -192(%rbp), %r13
    movq %r13, %rdi
    call won___won_mod_std_io_stdio__read_line
    leaq -216(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -216(%rbp), %r9
    movzbq 16(%r9), %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f146_b2785
    jmp L_f146_b2784
.p2align 5
L_f146_b2783:
    movq -168(%rbp), %r9
    movl $1, %r10d
    testq %r9, %r9
    je L_f146_b2807
    movq %r10, %r8
    jmp L_f146_b2808
L_f146_b2784:
    movl $1, %r9d
    movq %r9, -168(%rbp)
    jmp L_f146_b2783
L_f146_b2787:
    movq -272(%rbp), %r9
    testq %r9, %r9
    jne L_f146_b2790
L_f146_b2791:
    jmp L_f146_b2783
L_f146_b2793:
.p2align 5
L_f146_b2794:
    movq -272(%rbp), %r9
    testq %r9, %r9
    je L_f146_b2806
    jmp L_f146_b2805
L_f146_b2795:
    leaq -432(%rbp), %r9
    xorl %r10d, %r10d
    movq (%r9), %r11
    testq %r11, %r11
    je L_f146_b2799
    jmp L_f146_b2798
L_f146_b2796:
.p2align 5
L_f146_b2797:
    movq -400(%rbp), %r11
    testq %r11, %r11
    je L_f146_b2802
    jmp L_f146_b2801
L_f146_b2798:
    movq 8(%r9), %r11
    movq %r11, %rdi
    jmp L_f146_b2800
L_f146_b2799:
    movq %r10, %rdi
L_f146_b2800:
    movq %rdi, -160(%rbp)
    jmp L_f146_b2797
L_f146_b2802:
    movq -344(%rbp), %r9
    testq %r9, %r9
    jne L_f146_b2803
L_f146_b2804:
    jmp L_f146_b2794
L_f146_b2806:
    jmp L_f146_b2781
L_f146_b2807:
    movq -160(%rbp), %r9
    testq %r9, %r9
    setl %al
    movzbq %al, %r11
    movq %r11, %r8
L_f146_b2808:
    movl $1, %r9d
    testq %r8, %r8
    je L_f146_b2809
    movq %r9, %r10
    jmp L_f146_b2810
L_f146_b2809:
    movq -160(%rbp), %r8
    cmpq $16777216, %r8
    setg %al
    movzbq %al, %r11
    movq %r11, %r10
L_f146_b2810:
    testq %r10, %r10
    je L_f146_b2812
L_f146_b2811:
    jmp L_f146_b2780
L_f146_b2815:
L_f146_b2816:
    leaq -536(%rbp), %r13
    leaq -496(%rbp), %r10
    leaq -552(%rbp), %r11
    leaq L_str_541(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -576(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -584(%rbp)
    leaq -496(%rbp), %r10
    leaq -600(%rbp), %r11
    leaq L_str_542(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, %r8
    movq %r8, -608(%rbp)
    leaq -576(%rbp), %r10
    leaq -624(%rbp), %r11
    leaq L_str_543(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2818
L_f146_b2817:
    leaq -648(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -672(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -672(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -672(%rbp), %r10
    leaq -696(%rbp), %r11
    leaq L_str_544(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -672(%rbp), %r10
    movq -608(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -672(%rbp), %r10
    leaq -712(%rbp), %r11
    leaq L_str_545(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $269, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -672(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -672(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -728(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
    leaq -672(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    movq %rbx, %r14
    movq %r12, %r15
    jmp L_f146_b2819
L_f146_b2818:
    leaq -576(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_546(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $20, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    movl $1, %r9d
    testq %r8, %r8
    je L_f146_b2822
    movq %r9, -1584(%rbp)
    jmp L_f146_b2823
.p2align 5
L_f146_b2819:
    movq -584(%rbp), %r8
    testq %r8, %r8
    je L_f146_b2900
    jmp L_f146_b2899
L_f146_b2823:
    movq -1584(%rbp), %rax
    testq %rax, %rax
    je L_f146_b2825
L_f146_b2824:
    leaq -784(%rbp), %rax
    movq %rax, -1568(%rbp)
    leaq -496(%rbp), %r10
    leaq -800(%rbp), %r11
    leaq L_str_548(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq -1568(%rbp), %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -824(%rbp), %r8
    movq %r8, %rdi
    movq -1568(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -832(%rbp)
    leaq -824(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f146_b2828
    jmp L_f146_b2827
L_f146_b2825:
    leaq -576(%rbp), %r10
    leaq -872(%rbp), %r11
    leaq L_str_549(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $27, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2837
    jmp L_f146_b2836
.p2align 5
L_f146_b2826:
    jmp L_f146_b2819
L_f146_b2827:
    leaq -824(%rbp), %rax
    movq %rax, -1576(%rbp)
    testq %rbx, %rbx
    je L_f146_b2831
    jmp L_f146_b2830
L_f146_b2828:
    movq %rbx, %r13
    movq %r12, -1592(%rbp)
.p2align 5
L_f146_b2829:
    movq -832(%rbp), %r8
    testq %r8, %r8
    je L_f146_b2835
    jmp L_f146_b2834
L_f146_b2830:
    leaq -88(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f146_b2831:
    leaq -88(%rbp), %r8
    xorl %r9d, %r9d
    movq %r9, -832(%rbp)
    movq %r8, %rdi
    movq -1576(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1600(%rbp)
    leaq -856(%rbp), %rax
    movq %rax, -1608(%rbp)
    leaq -88(%rbp), %r10
    movq -1608(%rbp), %rdi
    movq %r10, %rsi
    call won_lsp_uri_to_path
    testq %r12, %r12
    je L_f146_b2833
L_f146_b2832:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f146_b2833:
    leaq -144(%rbp), %r8
    movq %r8, %rdi
    movq -1608(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1616(%rbp)
    leaq -88(%rbp), %r10
    leaq -144(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_lsp_publish_diagnostics
    movq -1600(%rbp), %r13
    movq -1616(%rbp), %rax
    movq %rax, -1592(%rbp)
    jmp L_f146_b2829
L_f146_b2835:
    movq %r13, %r14
    movq -1592(%rbp), %r15
    jmp L_f146_b2826
L_f146_b2836:
    leaq -896(%rbp), %r13
    leaq -496(%rbp), %r10
    leaq -912(%rbp), %r11
    leaq L_str_550(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -936(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -944(%rbp)
    leaq -936(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f146_b2840
    jmp L_f146_b2839
L_f146_b2837:
    leaq -576(%rbp), %r10
    leaq -984(%rbp), %r11
    leaq L_str_551(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $18, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2849
    jmp L_f146_b2848
.p2align 5
L_f146_b2838:
    jmp L_f146_b2826
L_f146_b2839:
    leaq -936(%rbp), %rax
    movq %rax, -1624(%rbp)
    testq %rbx, %rbx
    je L_f146_b2843
    jmp L_f146_b2842
L_f146_b2840:
    movq %rbx, %r13
    movq %r12, -1632(%rbp)
.p2align 5
L_f146_b2841:
    movq -608(%rbp), %r10
    leaq -88(%rbp), %r11
    leaq -144(%rbp), %rax
    movq %rax, -1640(%rbp)
    movq %r10, %rdi
    movq %r11, %rsi
    movq -1640(%rbp), %rdx
    call won_lsp_emit_symbols
    movq -944(%rbp), %r8
    testq %r8, %r8
    je L_f146_b2847
    jmp L_f146_b2846
L_f146_b2842:
    leaq -88(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f146_b2843:
    leaq -88(%rbp), %r8
    xorl %r9d, %r9d
    movq %r9, -944(%rbp)
    movq %r8, %rdi
    movq -1624(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1648(%rbp)
    leaq -968(%rbp), %rax
    movq %rax, -1656(%rbp)
    leaq -88(%rbp), %r10
    movq -1656(%rbp), %rdi
    movq %r10, %rsi
    call won_lsp_uri_to_path
    testq %r12, %r12
    jne L_f146_b2844
L_f146_b2845:
    leaq -144(%rbp), %r8
    movq %r8, %rdi
    movq -1656(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq -1648(%rbp), %r13
    movq %r8, -1632(%rbp)
    jmp L_f146_b2841
L_f146_b2847:
    movq %r13, %r14
    movq -1632(%rbp), %r15
    jmp L_f146_b2838
L_f146_b2848:
    leaq -1008(%rbp), %r13
    leaq -496(%rbp), %r10
    leaq -1024(%rbp), %r11
    leaq L_str_552(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -1048(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1056(%rbp)
    leaq -1048(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f146_b2852
    jmp L_f146_b2851
L_f146_b2849:
    leaq -576(%rbp), %r10
    leaq -1144(%rbp), %r11
    leaq L_str_555(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $23, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2861
    jmp L_f146_b2860
.p2align 5
L_f146_b2850:
    jmp L_f146_b2838
L_f146_b2851:
    leaq -1048(%rbp), %rax
    movq %rax, -1664(%rbp)
    testq %rbx, %rbx
    je L_f146_b2855
    jmp L_f146_b2854
L_f146_b2852:
    movq %rbx, %r13
    movq %r12, -1672(%rbp)
.p2align 5
L_f146_b2853:
    leaq -496(%rbp), %r10
    leaq -1096(%rbp), %r11
    leaq L_str_553(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, -1680(%rbp)
    leaq -496(%rbp), %r10
    leaq -1120(%rbp), %r11
    leaq L_str_554(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, -1688(%rbp)
    movq -608(%rbp), %r10
    leaq -144(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    movq -1680(%rbp), %rdx
    movq -1688(%rbp), %rcx
    call won_lsp_emit_hover
    movq -1056(%rbp), %r8
    testq %r8, %r8
    je L_f146_b2859
    jmp L_f146_b2858
L_f146_b2854:
    leaq -88(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f146_b2855:
    leaq -88(%rbp), %r8
    xorl %r9d, %r9d
    movq %r9, -1056(%rbp)
    movq %r8, %rdi
    movq -1664(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1696(%rbp)
    leaq -1080(%rbp), %rax
    movq %rax, -1704(%rbp)
    leaq -88(%rbp), %r10
    movq -1704(%rbp), %rdi
    movq %r10, %rsi
    call won_lsp_uri_to_path
    testq %r12, %r12
    jne L_f146_b2856
L_f146_b2857:
    leaq -144(%rbp), %r8
    movq %r8, %rdi
    movq -1704(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq -1696(%rbp), %r13
    movq %r8, -1672(%rbp)
    jmp L_f146_b2853
L_f146_b2859:
    movq %r13, %r14
    movq -1672(%rbp), %r15
    jmp L_f146_b2850
L_f146_b2860:
    leaq -1168(%rbp), %r13
    leaq -496(%rbp), %r10
    leaq -1184(%rbp), %r11
    leaq L_str_556(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -1208(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1216(%rbp)
    leaq -1208(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f146_b2864
    jmp L_f146_b2863
L_f146_b2861:
    leaq -576(%rbp), %r10
    leaq -1304(%rbp), %r11
    leaq L_str_559(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $23, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2873
    jmp L_f146_b2872
.p2align 5
L_f146_b2862:
    jmp L_f146_b2850
L_f146_b2863:
    leaq -1208(%rbp), %rax
    movq %rax, -1712(%rbp)
    testq %rbx, %rbx
    je L_f146_b2867
    jmp L_f146_b2866
L_f146_b2864:
    movq %rbx, %r13
    movq %r12, -1720(%rbp)
.p2align 5
L_f146_b2865:
    leaq -496(%rbp), %r10
    leaq -1256(%rbp), %r11
    leaq L_str_557(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, -1728(%rbp)
    leaq -496(%rbp), %r10
    leaq -1280(%rbp), %r11
    leaq L_str_558(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won_json_extract_i64
    movq %rax, -1736(%rbp)
    movq -608(%rbp), %r10
    leaq -88(%rbp), %r11
    leaq -144(%rbp), %rax
    movq %rax, -1744(%rbp)
    movq %r10, %rdi
    movq %r11, %rsi
    movq -1744(%rbp), %rdx
    movq -1728(%rbp), %rcx
    movq -1736(%rbp), %r8
    call won_lsp_emit_definition
    movq -1216(%rbp), %r8
    testq %r8, %r8
    je L_f146_b2871
    jmp L_f146_b2870
L_f146_b2866:
    leaq -88(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f146_b2867:
    leaq -88(%rbp), %r8
    xorl %r9d, %r9d
    movq %r9, -1216(%rbp)
    movq %r8, %rdi
    movq -1712(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1752(%rbp)
    leaq -1240(%rbp), %rax
    movq %rax, -1760(%rbp)
    leaq -88(%rbp), %r10
    movq -1760(%rbp), %rdi
    movq %r10, %rsi
    call won_lsp_uri_to_path
    testq %r12, %r12
    jne L_f146_b2868
L_f146_b2869:
    leaq -144(%rbp), %r8
    movq %r8, %rdi
    movq -1760(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq -1752(%rbp), %r13
    movq %r8, -1720(%rbp)
    jmp L_f146_b2865
L_f146_b2871:
    movq %r13, %r14
    movq -1720(%rbp), %r15
    jmp L_f146_b2862
L_f146_b2872:
    leaq -1328(%rbp), %r13
    leaq -496(%rbp), %r10
    leaq -1344(%rbp), %r11
    leaq L_str_560(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won_json_extract_str
    leaq -1368(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1376(%rbp)
    leaq -1368(%rbp), %r8
    movq 8(%r8), %r9
    testq %r9, %r9
    jbe L_f146_b2876
    jmp L_f146_b2875
L_f146_b2873:
    leaq -576(%rbp), %r10
    leaq -1416(%rbp), %r11
    leaq L_str_561(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $23, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2885
    jmp L_f146_b2884
.p2align 5
L_f146_b2874:
    jmp L_f146_b2862
L_f146_b2875:
    leaq -1368(%rbp), %rax
    movq %rax, -1768(%rbp)
    testq %rbx, %rbx
    je L_f146_b2879
    jmp L_f146_b2878
L_f146_b2876:
    movq %rbx, %r13
    movq %r12, -1776(%rbp)
.p2align 5
L_f146_b2877:
    movq -608(%rbp), %r10
    leaq -144(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won_lsp_emit_completion
    movq -1376(%rbp), %r8
    testq %r8, %r8
    je L_f146_b2883
    jmp L_f146_b2882
L_f146_b2878:
    leaq -88(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f146_b2879:
    leaq -88(%rbp), %r8
    xorl %r9d, %r9d
    movq %r9, -1376(%rbp)
    movq %r8, %rdi
    movq -1768(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movq $1, -1784(%rbp)
    leaq -1400(%rbp), %rax
    movq %rax, -1792(%rbp)
    leaq -88(%rbp), %r10
    movq -1792(%rbp), %rdi
    movq %r10, %rsi
    call won_lsp_uri_to_path
    testq %r12, %r12
    jne L_f146_b2880
L_f146_b2881:
    leaq -144(%rbp), %r8
    movq %r8, %rdi
    movq -1792(%rbp), %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq -1784(%rbp), %r13
    movq %r8, -1776(%rbp)
    jmp L_f146_b2877
L_f146_b2883:
    movq %r13, %r14
    movq -1776(%rbp), %r15
    jmp L_f146_b2874
L_f146_b2884:
    movq -608(%rbp), %r10
    movq %r10, %rdi
    call won_lsp_emit_code_action
    jmp L_f146_b2886
L_f146_b2885:
    leaq -576(%rbp), %r10
    leaq -1432(%rbp), %r11
    leaq L_str_562(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $8, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2888
    jmp L_f146_b2887
.p2align 5
L_f146_b2886:
    movq %rbx, %r14
    movq %r12, %r15
    jmp L_f146_b2874
L_f146_b2887:
    leaq -1456(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -1480(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1480(%rbp), %r10
    movq %r10, %rdi
    movl $123, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1480(%rbp), %r10
    leaq -1504(%rbp), %r11
    leaq L_str_563(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $21, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1480(%rbp), %r10
    movq -608(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_i64
    movq %rax, %r8
    leaq -1480(%rbp), %r10
    leaq -1520(%rbp), %r11
    leaq L_str_564(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1480(%rbp), %r10
    movq %r10, %rdi
    movl $125, %esi
    call won___won_mod_std_strings_string__string_push_byte
    movq %rax, %r8
    leaq -1480(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1536(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won_lsp_send
    leaq -1480(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2889
L_f146_b2888:
    leaq -576(%rbp), %r10
    leaq -1552(%rbp), %r11
    leaq L_str_565(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f146_b2893
    jmp L_f146_b2892
.p2align 5
L_f146_b2889:
    jmp L_f146_b2886
L_f146_b2892:
    movq -584(%rbp), %r8
    testq %r8, %r8
    je L_f146_b2896
    jmp L_f146_b2895
L_f146_b2893:
    jmp L_f146_b2889
L_f146_b2896:
    movq -504(%rbp), %r8
    testq %r8, %r8
    jne L_f146_b2897
L_f146_b2898:
    jmp L_f146_b2780
L_f146_b2900:
    movq -504(%rbp), %r8
    testq %r8, %r8
    jne L_f146_b2901
L_f146_b2902:
    movq %r14, %rbx
    movq %r15, %r12
    jmp L_f146_b2778
L_f146_b2904:
    testq %rbx, %rbx
    je L_f146_b2906
    jmp L_f146_b2905
L_f146_b2785:
    leaq -240(%rbp), %r13
    movq -216(%rbp), %r10
    leaq -216(%rbp), %r9
    movq 8(%r9), %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -264(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -272(%rbp)
    leaq -216(%rbp), %r10
    movq %r10, %rdi
    call won___won_mod_std_io_stdio__free_line
    leaq -264(%rbp), %r9
    movq 8(%r9), %r10
    testq %r10, %r10
    je L_f146_b2787
L_f146_b2788:
    leaq -264(%rbp), %r10
    leaq -288(%rbp), %r11
    leaq L_str_540(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %rdi
    movl $15, %r9d
    movq %r9, %rcx
    movq %rcx, (%rdi)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_starts_with
    movq %rax, %r9
    testq %r9, %r9
    je L_f146_b2793
    jmp L_f146_b2792
L_f146_b2790:
    xorl %r9d, %r9d
    movq %r9, -272(%rbp)
    leaq -264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2791
L_f146_b2792:
    leaq -312(%rbp), %r13
    movq -264(%rbp), %r10
    leaq 15(%r10), %r10
    leaq -264(%rbp), %r9
    movq 8(%r9), %r11
    subq $15, %r11
    movq %r13, %rdi
    movq %r10, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_from_bytes
    leaq -336(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -344(%rbp)
    leaq -368(%rbp), %r13
    leaq -336(%rbp), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_trim
    leaq -392(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -400(%rbp)
    leaq -416(%rbp), %r13
    leaq -392(%rbp), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_parse_i64
    leaq -432(%rbp), %r9
    movq %r9, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq -432(%rbp), %r10
    testq %r10, %r10
    je L_f146_b2796
    jmp L_f146_b2795
L_f146_b2801:
    xorl %r9d, %r9d
    movq %r9, -400(%rbp)
    leaq -392(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2802
L_f146_b2803:
    xorl %r9d, %r9d
    movq %r9, -344(%rbp)
    leaq -336(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2804
L_f146_b2805:
    xorl %r9d, %r9d
    movq %r9, -272(%rbp)
    leaq -264(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2806
L_f146_b2812:
    leaq -440(%rbp), %r8
    movq $0, (%r8)
    xorl %r8d, %r8d
    movq %r8, -448(%rbp)
    movq -160(%rbp), %r8
    movq %r8, %r10
    leaq -440(%rbp), %r11
    movq %r10, %rdi
    movq %r11, %rsi
    xorl %eax, %eax
    call won_rt_read_stdin_exact
    movq %rax, %r8
    movq %r8, -448(%rbp)
    leaq -472(%rbp), %r9
    movq $0, (%r9)
    leaq 8(%r9), %r11
    movq $0, (%r11)
    leaq 16(%r9), %r11
    movq $0, (%r11)
    leaq -496(%rbp), %r10
    movq %r10, %rdi
    movq %r9, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r9d
    movq %r9, -504(%rbp)
    testq %r8, %r8
    sete %al
    movzbq %al, %r10
    testq %r10, %r10
    sete %al
    movzbq %al, %r8
    testq %r8, %r8
    je L_f146_b2815
L_f146_b2814:
    leaq -496(%rbp), %r10
    movq -448(%rbp), %r13
    movq -440(%rbp), %r11
    movq %r10, %rdi
    movq %r13, %rsi
    movq %r11, %rdx
    call won___won_mod_std_strings_string__string_push_bytes
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_free
    movq %rax, %r8
    jmp L_f146_b2816
L_f146_b2822:
    leaq -576(%rbp), %r10
    leaq -760(%rbp), %r11
    leaq L_str_547(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $22, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    movq %r8, -1584(%rbp)
    jmp L_f146_b2823
L_f146_b2834:
    xorl %r8d, %r8d
    movq %r8, -832(%rbp)
    leaq -824(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2835
L_f146_b2844:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2845
L_f146_b2846:
    xorl %r8d, %r8d
    movq %r8, -944(%rbp)
    leaq -936(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2847
L_f146_b2856:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2857
L_f146_b2858:
    xorl %r8d, %r8d
    movq %r8, -1056(%rbp)
    leaq -1048(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2859
L_f146_b2868:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2869
L_f146_b2870:
    xorl %r8d, %r8d
    movq %r8, -1216(%rbp)
    leaq -1208(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2871
L_f146_b2880:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2881
L_f146_b2882:
    xorl %r8d, %r8d
    movq %r8, -1376(%rbp)
    leaq -1368(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2883
L_f146_b2895:
    xorl %r8d, %r8d
    movq %r8, -584(%rbp)
    leaq -576(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2896
L_f146_b2897:
    xorl %r8d, %r8d
    movq %r8, -504(%rbp)
    leaq -496(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2898
L_f146_b2899:
    xorl %r8d, %r8d
    movq %r8, -584(%rbp)
    leaq -576(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2900
L_f146_b2901:
    xorl %r8d, %r8d
    movq %r8, -504(%rbp)
    leaq -496(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2902
L_f146_b2903:
    leaq -144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f146_b2904
L_f146_b2905:
    leaq -88(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f146_b2906:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl won_cmd_bridge
.p2align 4
won_cmd_bridge:
    pushq %rbp
    movq %rsp, %rbp
    subq $2480, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
    movq %r13, -24(%rbp)
    movq %r14, -32(%rbp)
    movq %r15, -40(%rbp)
    movq %rdi, %r8
L_f147_b15423:
    movslq %r8d, %rbx
    cmpq $4, %rbx
    jl L_f147_b15424
L_f147_b15425:
    leaq -88(%rbp), %r12
    leaq -2384(%rbp), %r8
    movq $0, (%r8)
    leaq 8(%r8), %r10
    movq $0, (%r10)
    leaq 16(%r8), %r10
    movq $0, (%r10)
    leaq -2408(%rbp), %r9
    movq %r9, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %r8
    movl $2, %r9d
    movslq %r8d, %r8
    cmpq %r8, %r9
    jl L_f147_b15431
L_f147_b15430:
    leaq -2408(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    jmp L_f147_b15455
L_f147_b15434:
    xorl %r8d, %r8d
    movq %r8, %r9
    jmp L_f147_b15440
L_f147_b15435:
    testq %r15, %r15
    ja L_f147_b15437
L_f147_b15438:
L_f147_b15439:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movb $0, (%r8,%r10,1)
    movl $1, %r8d
    movq %r8, %r9
L_f147_b15440:
    leaq -2408(%rbp), %r8
    movq %r12, %rdi
    movq %r8, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
L_f147_b15455:
    leaq -112(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -144(%rbp), %r12
    movq %r12, %rdi
    movl $3, %esi
    call won_arg_str
    leaq -168(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -112(%rbp), %r10
    leaq -192(%rbp), %r11
    leaq L_str_567(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f147_b15457
L_f147_b15456:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_is_valid_pkg_name
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f147_b15460
    jmp L_f147_b15459
L_f147_b15457:
    leaq -112(%rbp), %r10
    leaq -1456(%rbp), %r11
    leaq L_str_591(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f147_b15505
    jmp L_f147_b15504
L_f147_b15460:
L_f147_b15461:
    leaq -248(%rbp), %r13
    leaq -264(%rbp), %r10
    leaq L_str_570(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $1, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -288(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r13d
    cmpq $5, %rbx
    jl L_f147_b15467
    jmp L_f147_b15466
L_f147_b15462:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15463:
L_f147_b15464:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15465
L_f147_b15467:
    movq %r13, %r12
.p2align 5
L_f147_b15468:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_is_valid_version_spec
    movq %rax, %r9
    testq %r9, %r9
    sete %al
    movzbq %al, %r10
    movl $1, %r9d
    testq %r10, %r10
    je L_f147_b15471
    movq %r9, %r8
    jmp L_f147_b15472
L_f147_b15469:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15470:
    leaq -288(%rbp), %r9
    movq %r9, %rdi
    movq %rbx, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r12d
    jmp L_f147_b15468
L_f147_b15472:
    testq %r8, %r8
    jne L_f147_b15473
L_f147_b15474:
L_f147_b15475:
    leaq -376(%rbp), %r13
    leaq -392(%rbp), %r10
    leaq L_str_573(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $12, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -416(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -416(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -440(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -464(%rbp), %r13
    leaq -416(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -480(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -504(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -504(%rbp), %r10
    leaq -528(%rbp), %r11
    leaq L_str_574(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -504(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -544(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r10, %rdi
    call won___won_mod_std_fs_fs__mkdir_all
    movq %rax, %r8
    leaq -576(%rbp), %r13
    leaq -416(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -592(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -616(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -616(%rbp), %r10
    leaq -640(%rbp), %r11
    leaq L_str_575(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -664(%rbp), %r13
    leaq -680(%rbp), %r10
    leaq L_str_576(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $29, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -704(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -704(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -728(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -744(%rbp), %r11
    leaq L_str_577(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $87, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -760(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -776(%rbp), %r11
    leaq L_str_578(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -792(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -704(%rbp), %r10
    leaq -808(%rbp), %r11
    leaq L_str_579(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $2, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -616(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -824(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -704(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -840(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -872(%rbp), %r13
    leaq -504(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -888(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -912(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -912(%rbp), %r10
    leaq -936(%rbp), %r11
    leaq L_str_580(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -960(%rbp), %r13
    leaq -976(%rbp), %r10
    leaq L_str_581(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $40, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1000(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1000(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1024(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1000(%rbp), %r10
    leaq -1040(%rbp), %r11
    leaq L_str_582(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $26, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -912(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1056(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1000(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1072(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    leaq -1104(%rbp), %r13
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1120(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1144(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1144(%rbp), %r10
    leaq -1168(%rbp), %r11
    leaq L_str_583(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1192(%rbp), %r13
    leaq -1208(%rbp), %r10
    leaq L_str_584(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $41, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1232(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1232(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1256(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1232(%rbp), %r10
    leaq -1272(%rbp), %r11
    leaq L_str_585(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $30, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1232(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1288(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1232(%rbp), %r10
    leaq -1304(%rbp), %r11
    leaq L_str_586(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $98, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1232(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1320(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1232(%rbp), %r10
    leaq -1336(%rbp), %r11
    leaq L_str_587(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $28, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1144(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1352(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1232(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1368(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r13
    leaq L_str_588(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $27, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -616(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r14
    movq %r13, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_589(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $2, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -912(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r14
    movq %r13, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_590(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $6, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -1144(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r14
    movq %r13, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r14
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r14, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f147_b15482
L_f147_b15477:
L_f147_b15478:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15479:
L_f147_b15480:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15481
L_f147_b15482:
    leaq -1232(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15483:
L_f147_b15484:
    leaq -1144(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15485:
L_f147_b15486:
    leaq -1000(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15487:
L_f147_b15488:
    leaq -912(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15489:
L_f147_b15490:
    leaq -704(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15491:
L_f147_b15492:
    leaq -616(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15493:
L_f147_b15494:
    leaq -504(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15495:
L_f147_b15496:
    leaq -416(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15497:
    testq %r12, %r12
    jne L_f147_b15498
L_f147_b15499:
L_f147_b15500:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15501:
L_f147_b15502:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15503
L_f147_b15505:
L_f147_b15506:
    leaq -112(%rbp), %r10
    leaq -1768(%rbp), %r11
    leaq L_str_598(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f147_b15523
    jmp L_f147_b15522
L_f147_b15508:
L_f147_b15509:
    leaq -1512(%rbp), %r12
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1528(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1552(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1552(%rbp), %r10
    leaq -1576(%rbp), %r11
    leaq L_str_594(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1600(%rbp), %r12
    leaq -1616(%rbp), %r10
    leaq L_str_595(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $138, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r12, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1640(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1640(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1664(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1640(%rbp), %r10
    leaq -1680(%rbp), %r11
    leaq L_str_596(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1552(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1696(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1640(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1712(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_597(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $25, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -1552(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f147_b15514
L_f147_b15510:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15511:
L_f147_b15512:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15513
L_f147_b15514:
    leaq -1640(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15515:
L_f147_b15516:
    leaq -1552(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15517:
L_f147_b15518:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15519:
L_f147_b15520:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15521
L_f147_b15523:
L_f147_b15524:
    leaq -2080(%rbp), %r8
    leaq L_str_607(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $40, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f147_b15540
L_f147_b15526:
L_f147_b15527:
    leaq -1824(%rbp), %r13
    leaq -1840(%rbp), %r10
    leaq L_str_601(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $14, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1864(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -1872(%rbp)
    leaq -1896(%rbp), %r13
    leaq -1912(%rbp), %r10
    leaq L_str_602(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r13, %rdi
    movq %r10, %rsi
    call won___won_mod_std_strings_string__string_from
    leaq -1936(%rbp), %r8
    movq %r8, %rdi
    movq %r13, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    leaq -1936(%rbp), %r10
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -1960(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1936(%rbp), %r10
    leaq -1976(%rbp), %r11
    leaq L_str_603(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $50, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_push_str
    movq %rax, %r8
    leaq -1864(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r9
    movq (%r10), %r8
    leaq -1992(%rbp), %r10
    movq %r9, (%r10)
    movq %r8, 8(%r10)
    leaq -1936(%rbp), %r8
    leaq 8(%r8), %r11
    movq (%r8), %r9
    movq (%r11), %r8
    leaq -2008(%rbp), %r11
    movq %r9, (%r11)
    movq %r8, 8(%r11)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_fs_fs__write_string
    movq %rax, %r8
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r13
    leaq L_str_604(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $26, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -1864(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r14
    movq %r13, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_605(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $6, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r14
    movq %r13, %rdi
    movq %r11, %rsi
    movq %r14, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_606(%rip), %r10
    movq %r13, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r14
    movq %r13, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r14, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f147_b15532
L_f147_b15528:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15529:
L_f147_b15530:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15531
L_f147_b15532:
    leaq -1936(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15533:
    movq -1872(%rbp), %r8
    testq %r8, %r8
    jne L_f147_b15534
L_f147_b15535:
L_f147_b15536:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15537:
L_f147_b15538:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15539
L_f147_b15540:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f147_b15541:
L_f147_b15542:
    leaq -112(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15543
L_f147_b15424:
    leaq -64(%rbp), %r8
    leaq L_str_566(%rip), %r9
    movq %r9, %rcx
    movq %rcx, (%r8)
    leaq 8(%r8), %r10
    movl $58, %r9d
    movq %r9, %rcx
    movq %rcx, (%r10)
    movq (%r8), %r10
    movq %r10, %rdi
    xorl %eax, %eax
    call puts
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15431:
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_ptr
    movq %rax, %r14
    movl $2, %edi
    xorl %eax, %eax
    call won_rt_argv_len
    movq %rax, %r15
    leaq -2408(%rbp), %r13
    movq %r13, %rdi
    movq %r15, %rsi
    call won___won_mod_std_strings_string__string_reserve
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f147_b15435
    jmp L_f147_b15434
L_f147_b15437:
    movq (%r13), %r8
    movq 8(%r13), %r10
    movq %r8, %r11
    addq %r10, %r11
    movq %r11, %rdi
    movq %r14, %rsi
    movq %r15, %rdx
    xorl %eax, %eax
    call won_rt_memcpy
    movq %rax, %r8
    movq 8(%r13), %r8
    addq %r15, %r8
    movq %r8, 8(%r13)
    jmp L_f147_b15439
L_f147_b15459:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_568(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $38, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_569(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f147_b15462
L_f147_b15465:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15466:
    leaq -320(%rbp), %rbx
    movq %rbx, %rdi
    movl $4, %esi
    call won_arg_str
    jmp L_f147_b15469
L_f147_b15471:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_has_unsafe_toml_char
    movq %rax, %r9
    movq %r9, %r8
    jmp L_f147_b15472
L_f147_b15473:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_571(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $41, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -288(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_572(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
    testq %r12, %r12
    je L_f147_b15477
L_f147_b15476:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15477
L_f147_b15481:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15498:
    leaq -288(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15499
L_f147_b15503:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15504:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_is_valid_pkg_name
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f147_b15508
L_f147_b15507:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %rbx
    leaq L_str_592(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $46, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r12
    movq %rbx, %rdi
    movq %r11, %rsi
    movq %r12, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_593(%rip), %r10
    movq %rbx, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r12
    movq %rbx, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r12, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f147_b15510
L_f147_b15513:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15521:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15522:
    leaq -168(%rbp), %r10
    movq %r10, %rdi
    call won_is_valid_header_name
    movq %rax, %r8
    testq %r8, %r8
    sete %al
    movzbq %al, %r9
    testq %r9, %r9
    je L_f147_b15526
L_f147_b15525:
    xorl %eax, %eax
    call won_rt_fstr_new
    movq %rax, %r12
    leaq L_str_599(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $45, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq -168(%rbp), %r8
    leaq 8(%r8), %r10
    movq (%r8), %r11
    movq (%r10), %r13
    movq %r12, %rdi
    movq %r11, %rsi
    movq %r13, %rdx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    leaq L_str_600(%rip), %r10
    movq %r12, %rdi
    movq %r10, %rsi
    movl $1, %edx
    xorl %eax, %eax
    call won_rt_fstr_push_str
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_ptr
    movq %rax, %r13
    movq %r12, %rdi
    xorl %eax, %eax
    call won_rt_fstr_len
    movq %rax, %r8
    movq %r13, %rdi
    xorl %eax, %eax
    call puts
    jmp L_f147_b15528
L_f147_b15531:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15534:
    xorl %r8d, %r8d
    movq %r8, -1872(%rbp)
    leaq -1864(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
    jmp L_f147_b15535
L_f147_b15539:
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret
L_f147_b15543:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq -24(%rbp), %r13
    movq -32(%rbp), %r14
    movq -40(%rbp), %r15
    movq %rbp, %rsp
    popq %rbp
    ret

.globl main
.p2align 4
main:
    pushq %rbp
    movq %rsp, %rbp
    subq $592, %rsp
    movq %rbx, -8(%rbp)
    movq %r12, -16(%rbp)
L_f148_b2999:
    xorl %eax, %eax
    call won_rt_argc
    movq %rax, %rbx
    movslq %ebx, %r9
    cmpq $2, %r9
    jge L_f148_b3001
L_f148_b3000:
    call won_print_usage
    xorl %eax, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3001:
    leaq -48(%rbp), %r12
    movq %r12, %rdi
    movl $1, %esi
    call won_arg_str
    leaq -72(%rbp), %r8
    movq %r8, %rdi
    movq %r12, %rsi
    movq (%rsi), %rax
    movq %rax, (%rdi)
    movq 8(%rsi), %rax
    movq %rax, 8(%rdi)
    movq 16(%rsi), %rax
    movq %rax, 16(%rdi)
    movl $1, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    leaq -96(%rbp), %r11
    leaq L_str_608(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    movl $1, %r9d
    testq %r8, %r8
    je L_f148_b3003
    movq %r9, %r10
    jmp L_f148_b3004
L_f148_b3003:
    leaq -72(%rbp), %r11
    leaq -112(%rbp), %r12
    leaq L_str_609(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r12)
    leaq 8(%r12), %r9
    movl $9, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r11, %rdi
    movq %r12, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    movq %r8, %r10
L_f148_b3004:
    testq %r10, %r10
    je L_f148_b3006
L_f148_b3005:
    movq %rbx, %rdi
    call won_cmd_version
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3009
    jmp L_f148_b3008
L_f148_b3006:
    leaq -72(%rbp), %r10
    leaq -128(%rbp), %r11
    leaq L_str_610(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3011
    jmp L_f148_b3010
L_f148_b3008:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3009:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3010:
    movq %rbx, %rdi
    call won_cmd_doctor
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3014
    jmp L_f148_b3013
L_f148_b3011:
    leaq -72(%rbp), %r10
    leaq -144(%rbp), %r11
    leaq L_str_611(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3016
    jmp L_f148_b3015
L_f148_b3013:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3014:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3015:
    movq %rbx, %rdi
    call won_cmd_new
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3019
    jmp L_f148_b3018
L_f148_b3016:
    leaq -72(%rbp), %r10
    leaq -160(%rbp), %r11
    leaq L_str_612(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3021
    jmp L_f148_b3020
L_f148_b3018:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3019:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3020:
    leaq -176(%rbp), %r10
    leaq L_str_613(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %rbx, %rsi
    movl $2, %edx
    call won_pass_through_wonc
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3024
    jmp L_f148_b3023
L_f148_b3021:
    leaq -72(%rbp), %r10
    leaq -192(%rbp), %r11
    leaq L_str_614(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3026
    jmp L_f148_b3025
L_f148_b3023:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3024:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3025:
    leaq -208(%rbp), %r10
    leaq L_str_615(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %rbx, %rsi
    movl $2, %edx
    call won_pass_through_wonc
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3029
    jmp L_f148_b3028
L_f148_b3026:
    leaq -72(%rbp), %r10
    leaq -224(%rbp), %r11
    leaq L_str_616(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3031
    jmp L_f148_b3030
L_f148_b3028:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3029:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3030:
    leaq -240(%rbp), %r10
    leaq L_str_617(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %rbx, %rsi
    movl $2, %edx
    call won_pass_through_wonc
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3034
    jmp L_f148_b3033
L_f148_b3031:
    leaq -72(%rbp), %r10
    leaq -256(%rbp), %r11
    leaq L_str_618(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3036
    jmp L_f148_b3035
L_f148_b3033:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3034:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3035:
    leaq -272(%rbp), %r10
    leaq L_str_619(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %rbx, %rsi
    movl $2, %edx
    call won_pass_through_wonc
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3039
    jmp L_f148_b3038
L_f148_b3036:
    leaq -72(%rbp), %r10
    leaq -288(%rbp), %r11
    leaq L_str_620(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3041
    jmp L_f148_b3040
L_f148_b3038:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3039:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3040:
    movq %rbx, %rdi
    call won_cmd_run
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3044
    jmp L_f148_b3043
L_f148_b3041:
    leaq -72(%rbp), %r10
    leaq -304(%rbp), %r11
    leaq L_str_621(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $4, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3046
    jmp L_f148_b3045
L_f148_b3043:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3044:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3045:
    movq %rbx, %rdi
    call won_cmd_test
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3049
    jmp L_f148_b3048
L_f148_b3046:
    leaq -72(%rbp), %r10
    leaq -320(%rbp), %r11
    leaq L_str_622(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3051
    jmp L_f148_b3050
L_f148_b3048:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3049:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3050:
    movq %rbx, %rdi
    call won_cmd_fmt
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3054
    jmp L_f148_b3053
L_f148_b3051:
    leaq -72(%rbp), %r10
    leaq -336(%rbp), %r11
    leaq L_str_623(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3056
    jmp L_f148_b3055
L_f148_b3053:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3054:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3055:
    movq %rbx, %rdi
    call won_cmd_explain
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3059
    jmp L_f148_b3058
L_f148_b3056:
    leaq -72(%rbp), %r10
    leaq -352(%rbp), %r11
    leaq L_str_624(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3061
    jmp L_f148_b3060
L_f148_b3058:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3059:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3060:
    movq %rbx, %rdi
    call won_cmd_fix
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3064
    jmp L_f148_b3063
L_f148_b3061:
    leaq -72(%rbp), %r10
    leaq -368(%rbp), %r11
    leaq L_str_625(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3066
    jmp L_f148_b3065
L_f148_b3063:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3064:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3065:
    leaq -384(%rbp), %r10
    leaq L_str_626(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $5, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %rbx, %rsi
    movl $2, %edx
    call won_pass_through_wonc
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3069
    jmp L_f148_b3068
L_f148_b3066:
    leaq -72(%rbp), %r10
    leaq -400(%rbp), %r11
    leaq L_str_627(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3071
    jmp L_f148_b3070
L_f148_b3068:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3069:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3070:
    leaq -416(%rbp), %r10
    leaq L_str_628(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r10)
    leaq 8(%r10), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %rbx, %rsi
    movl $2, %edx
    call won_pass_through_wonc
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3074
    jmp L_f148_b3073
L_f148_b3071:
    leaq -72(%rbp), %r10
    leaq -432(%rbp), %r11
    leaq L_str_629(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3076
    jmp L_f148_b3075
L_f148_b3073:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3074:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3075:
    movq %rbx, %rdi
    call won_cmd_context
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3079
    jmp L_f148_b3078
L_f148_b3076:
    leaq -72(%rbp), %r10
    leaq -448(%rbp), %r11
    leaq L_str_630(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $11, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3081
    jmp L_f148_b3080
L_f148_b3078:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3079:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3080:
    movq %rbx, %rdi
    call won_cmd_agent_rules
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3084
    jmp L_f148_b3083
L_f148_b3081:
    leaq -72(%rbp), %r10
    leaq -464(%rbp), %r11
    leaq L_str_631(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3086
    jmp L_f148_b3085
L_f148_b3083:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3084:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3085:
    movq %rbx, %rdi
    call won_cmd_profile
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3089
    jmp L_f148_b3088
L_f148_b3086:
    leaq -72(%rbp), %r10
    leaq -480(%rbp), %r11
    leaq L_str_632(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3091
    jmp L_f148_b3090
L_f148_b3088:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3089:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3090:
    movq %rbx, %rdi
    call won_cmd_audit_deps
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3094
    jmp L_f148_b3093
L_f148_b3091:
    leaq -72(%rbp), %r10
    leaq -496(%rbp), %r11
    leaq L_str_633(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3096
    jmp L_f148_b3095
L_f148_b3093:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3094:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3095:
    movq %rbx, %rdi
    call won_cmd_add
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3099
    jmp L_f148_b3098
L_f148_b3096:
    leaq -72(%rbp), %r10
    leaq -512(%rbp), %r11
    leaq L_str_634(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3101
    jmp L_f148_b3100
L_f148_b3098:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3099:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3100:
    movq %rbx, %rdi
    call won_cmd_bridge
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3104
    jmp L_f148_b3103
L_f148_b3101:
    leaq -72(%rbp), %r10
    leaq -528(%rbp), %r11
    leaq L_str_635(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $7, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3106
    jmp L_f148_b3105
L_f148_b3103:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3104:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3105:
    movq %rbx, %rdi
    call won_cmd_publish
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3109
    jmp L_f148_b3108
L_f148_b3106:
    leaq -72(%rbp), %r10
    leaq -544(%rbp), %r11
    leaq L_str_636(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $6, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3111
    jmp L_f148_b3110
L_f148_b3108:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3109:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3110:
    movq %rbx, %rdi
    call won_cmd_update
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3114
    jmp L_f148_b3113
L_f148_b3111:
    leaq -72(%rbp), %r10
    leaq -560(%rbp), %r11
    leaq L_str_637(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $10, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3116
    jmp L_f148_b3115
L_f148_b3113:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3114:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3115:
    movq %rbx, %rdi
    call won_cmd_audit_caps
    movq %rax, %r12
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3119
    jmp L_f148_b3118
L_f148_b3116:
    leaq -72(%rbp), %r10
    leaq -576(%rbp), %r11
    leaq L_str_638(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3121
    jmp L_f148_b3120
L_f148_b3118:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3119:
    movq %r12, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3120:
    call won_cmd_rpc
    movq %rax, %rbx
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3124
    jmp L_f148_b3123
L_f148_b3121:
    leaq -72(%rbp), %r10
    leaq -592(%rbp), %r11
    leaq L_str_639(%rip), %r8
    movq %r8, %rcx
    movq %rcx, (%r11)
    leaq 8(%r11), %r9
    movl $3, %r8d
    movq %r8, %rcx
    movq %rcx, (%r9)
    movq %r10, %rdi
    movq %r11, %rsi
    call won___won_mod_std_strings_string__string_eq_str
    movq %rax, %r8
    testq %r8, %r8
    je L_f148_b3126
    jmp L_f148_b3125
L_f148_b3123:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3124:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3125:
    call won_cmd_lsp
    movq %rax, %rbx
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3129
    jmp L_f148_b3128
L_f148_b3126:
    call won_print_usage
    movq -80(%rbp), %r8
    testq %r8, %r8
    je L_f148_b3131
    jmp L_f148_b3130
L_f148_b3128:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3129:
    movq %rbx, %rax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret
L_f148_b3130:
    xorl %r8d, %r8d
    movq %r8, -80(%rbp)
    leaq -72(%rbp), %r10
    movq %r10, %rdi
    call won_String__drop
L_f148_b3131:
    movl $1, %eax
    movq -8(%rbp), %rbx
    movq -16(%rbp), %r12
    movq %rbp, %rsp
    popq %rbp
    ret

.section .rodata
L_str_0:
    .byte 116, 114, 117, 101, 0
L_str_1:
    .byte 102, 97, 108, 115, 101, 0
L_str_2:
    .byte 10, 0
L_str_3:
    .byte 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102, 0
L_str_4:
    .byte 92, 34, 0
L_str_5:
    .byte 92, 92, 0
L_str_6:
    .byte 92, 110, 0
L_str_7:
    .byte 92, 114, 0
L_str_8:
    .byte 92, 116, 0
L_str_9:
    .byte 87, 79, 78, 67, 95, 66, 73, 78, 0
L_str_10:
    .byte 119, 111, 110, 99, 0
L_str_11:
    .byte 87, 79, 78, 95, 72, 79, 77, 69, 0
L_str_12:
    .byte 47, 98, 105, 110, 47, 119, 111, 110, 99, 0
L_str_13:
    .byte 119, 111, 110, 99, 0
L_str_14:
    .byte 119, 111, 110, 32, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 32, 226, 128, 148, 32, 85, 110, 105, 102, 105, 101, 100, 32, 87, 79, 78, 32, 84, 111, 111, 108, 99, 104, 97, 105, 110, 32, 40, 65, 69, 84, 72, 69, 82, 32, 67, 111, 114, 101, 44, 32, 122, 101, 114, 111, 32, 80, 121, 116, 104, 111, 110, 47, 71, 111, 32, 114, 117, 110, 116, 105, 109, 101, 41, 0
L_str_15:
    .byte 85, 115, 97, 103, 101, 58, 32, 119, 111, 110, 32, 60, 99, 111, 109, 109, 97, 110, 100, 62, 32, 91, 111, 112, 116, 105, 111, 110, 115, 93, 0
L_str_16:
    .byte 67, 111, 109, 109, 97, 110, 100, 115, 58, 0
L_str_17:
    .byte 32, 32, 118, 101, 114, 115, 105, 111, 110, 32, 124, 32, 100, 111, 99, 116, 111, 114, 32, 124, 32, 110, 101, 119, 32, 124, 32, 99, 104, 101, 99, 107, 32, 124, 32, 98, 117, 105, 108, 100, 32, 124, 32, 114, 117, 110, 32, 124, 32, 101, 118, 97, 108, 32, 124, 32, 103, 114, 97, 112, 104, 32, 124, 32, 116, 101, 115, 116, 32, 124, 32, 102, 109, 116, 0
L_str_18:
    .byte 32, 32, 97, 100, 100, 32, 124, 32, 98, 114, 105, 100, 103, 101, 32, 124, 32, 97, 117, 100, 105, 116, 45, 99, 97, 112, 115, 32, 124, 32, 97, 117, 100, 105, 116, 45, 100, 101, 112, 115, 32, 124, 32, 101, 120, 112, 108, 97, 105, 110, 32, 124, 32, 102, 105, 120, 32, 124, 32, 113, 117, 101, 114, 121, 32, 124, 32, 105, 110, 115, 112, 101, 99, 116, 32, 124, 32, 99, 111, 110, 116, 101, 120, 116, 32, 124, 32, 97, 103, 101, 110, 116, 45, 114, 117, 108, 101, 115, 32, 124, 32, 114, 112, 99, 32, 124, 32, 108, 115, 112, 32, 124, 32, 112, 114, 111, 102, 105, 108, 101, 0
L_str_19:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_20:
    .byte 123, 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 118, 101, 114, 115, 105, 111, 110, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 119, 111, 110, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 34, 44, 34, 99, 111, 109, 112, 105, 108, 101, 114, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 34, 44, 34, 114, 117, 110, 116, 105, 109, 101, 34, 58, 34, 110, 97, 116, 105, 118, 101, 45, 119, 111, 110, 34, 44, 34, 112, 121, 116, 104, 111, 110, 95, 100, 101, 112, 101, 110, 100, 101, 110, 99, 121, 34, 58, 102, 97, 108, 115, 101, 44, 34, 103, 111, 95, 100, 101, 112, 101, 110, 100, 101, 110, 99, 121, 34, 58, 102, 97, 108, 115, 101, 125, 0
L_str_21:
    .byte 119, 111, 110, 32, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 32, 40, 99, 111, 109, 112, 105, 108, 101, 114, 32, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 44, 32, 122, 101, 114, 111, 32, 80, 121, 116, 104, 111, 110, 47, 71, 111, 32, 114, 117, 110, 116, 105, 109, 101, 41, 0
L_str_22:
    .byte 118, 101, 114, 115, 105, 111, 110, 0
L_str_23:
    .byte 45, 45, 118, 101, 114, 115, 105, 111, 110, 0
L_str_24:
    .byte 99, 99, 0
L_str_25:
    .byte 115, 116, 100, 47, 114, 117, 110, 116, 105, 109, 101, 47, 119, 111, 110, 95, 114, 116, 46, 104, 0
L_str_26:
    .byte 87, 79, 78, 95, 72, 79, 77, 69, 0
L_str_27:
    .byte 47, 115, 116, 100, 47, 114, 117, 110, 116, 105, 109, 101, 47, 119, 111, 110, 95, 114, 116, 46, 104, 0
L_str_28:
    .byte 72, 79, 77, 69, 0
L_str_29:
    .byte 47, 46, 119, 111, 110, 47, 115, 116, 100, 47, 114, 117, 110, 116, 105, 109, 101, 47, 119, 111, 110, 95, 114, 116, 46, 104, 0
L_str_30:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_31:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 100, 111, 99, 116, 111, 114, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 0
L_str_32:
    .byte 111, 107, 0
L_str_33:
    .byte 100, 101, 103, 114, 97, 100, 101, 100, 0
L_str_34:
    .byte 34, 44, 34, 119, 111, 110, 99, 95, 112, 97, 116, 104, 34, 58, 34, 0
L_str_35:
    .byte 34, 44, 34, 119, 111, 110, 99, 95, 111, 107, 34, 58, 0
L_str_36:
    .byte 44, 34, 99, 99, 95, 111, 107, 34, 58, 0
L_str_37:
    .byte 44, 34, 114, 117, 110, 116, 105, 109, 101, 95, 104, 101, 97, 100, 101, 114, 95, 102, 111, 117, 110, 100, 34, 58, 0
L_str_38:
    .byte 44, 34, 112, 121, 116, 104, 111, 110, 95, 100, 101, 112, 101, 110, 100, 101, 110, 99, 121, 34, 58, 102, 97, 108, 115, 101, 44, 34, 103, 111, 95, 100, 101, 112, 101, 110, 100, 101, 110, 99, 121, 34, 58, 102, 97, 108, 115, 101, 0
L_str_39:
    .byte 119, 111, 110, 32, 100, 111, 99, 116, 111, 114, 58, 32, 119, 111, 110, 99, 61, 0
L_str_40:
    .byte 32, 40, 111, 107, 61, 0
L_str_41:
    .byte 41, 44, 32, 99, 99, 95, 111, 107, 61, 0
L_str_42:
    .byte 44, 32, 114, 117, 110, 116, 105, 109, 101, 95, 104, 61, 0
L_str_43:
    .byte 35, 32, 87, 79, 78, 32, 80, 114, 111, 106, 101, 99, 116, 32, 65, 73, 32, 65, 103, 101, 110, 116, 32, 82, 117, 108, 101, 115, 32, 40, 118, 50, 46, 54, 41, 10, 10, 0
L_str_44:
    .byte 45, 32, 85, 115, 101, 32, 96, 119, 111, 110, 32, 99, 104, 101, 99, 107, 32, 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 32, 60, 102, 105, 108, 101, 62, 96, 32, 98, 101, 102, 111, 114, 101, 32, 101, 100, 105, 116, 105, 110, 103, 32, 111, 114, 32, 100, 101, 99, 108, 97, 114, 105, 110, 103, 32, 115, 117, 99, 99, 101, 115, 115, 46, 10, 0
L_str_45:
    .byte 45, 32, 85, 115, 101, 32, 96, 119, 111, 110, 32, 113, 117, 101, 114, 121, 32, 60, 102, 105, 108, 101, 62, 32, 45, 45, 107, 105, 110, 100, 61, 115, 121, 109, 98, 111, 108, 45, 100, 101, 102, 124, 116, 121, 112, 101, 45, 97, 116, 124, 114, 101, 102, 101, 114, 101, 110, 99, 101, 115, 124, 99, 97, 108, 108, 45, 103, 114, 97, 112, 104, 124, 111, 119, 110, 101, 114, 115, 104, 105, 112, 45, 115, 116, 97, 116, 101, 124, 102, 102, 105, 45, 99, 111, 110, 116, 114, 97, 99, 116, 115, 124, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 96, 32, 102, 111, 114, 32, 101, 120, 97, 99, 116, 32, 99, 111, 109, 112, 105, 108, 101, 114, 32, 102, 97, 99, 116, 115, 46, 10, 0
L_str_46:
    .byte 45, 32, 87, 114, 97, 112, 32, 97, 108, 108, 32, 102, 111, 114, 101, 105, 103, 110, 32, 67, 32, 99, 97, 108, 108, 115, 32, 105, 110, 32, 101, 120, 112, 108, 105, 99, 105, 116, 32, 96, 117, 110, 115, 97, 102, 101, 58, 96, 32, 98, 108, 111, 99, 107, 115, 32, 40, 96, 87, 79, 78, 45, 83, 69, 67, 45, 48, 48, 49, 96, 41, 46, 10, 0
L_str_47:
    .byte 45, 32, 80, 114, 101, 102, 101, 114, 32, 96, 119, 111, 110, 32, 102, 105, 120, 32, 45, 45, 100, 114, 121, 45, 114, 117, 110, 96, 32, 116, 104, 101, 110, 32, 96, 119, 111, 110, 32, 102, 105, 120, 32, 45, 45, 97, 112, 112, 108, 121, 96, 32, 102, 111, 114, 32, 100, 101, 116, 101, 114, 109, 105, 110, 105, 115, 116, 105, 99, 32, 100, 105, 97, 103, 110, 111, 115, 116, 105, 99, 115, 32, 114, 101, 112, 97, 105, 114, 46, 10, 0
L_str_48:
    .byte 45, 32, 65, 118, 111, 105, 100, 32, 111, 118, 101, 114, 108, 97, 112, 112, 105, 110, 103, 32, 96, 38, 109, 117, 116, 96, 32, 98, 111, 114, 114, 111, 119, 115, 32, 105, 110, 32, 97, 32, 115, 105, 110, 103, 108, 101, 32, 99, 97, 108, 108, 32, 101, 120, 112, 114, 101, 115, 115, 105, 111, 110, 32, 40, 96, 87, 79, 78, 45, 77, 69, 77, 45, 48, 48, 53, 96, 41, 46, 10, 0
L_str_49:
    .byte 119, 111, 110, 32, 110, 101, 119, 32, 101, 114, 114, 111, 114, 58, 32, 109, 105, 115, 115, 105, 110, 103, 32, 112, 114, 111, 106, 101, 99, 116, 32, 110, 97, 109, 101, 0
L_str_50:
    .byte 119, 111, 110, 32, 110, 101, 119, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 112, 114, 111, 106, 101, 99, 116, 32, 110, 97, 109, 101, 32, 39, 0
L_str_51:
    .byte 39, 32, 40, 117, 115, 101, 32, 108, 111, 119, 101, 114, 99, 97, 115, 101, 32, 108, 101, 116, 116, 101, 114, 115, 44, 32, 100, 105, 103, 105, 116, 115, 44, 32, 39, 45, 39, 32, 111, 114, 32, 39, 95, 39, 41, 0
L_str_52:
    .byte 109, 105, 110, 105, 109, 97, 108, 45, 99, 108, 105, 0
L_str_53:
    .byte 45, 45, 116, 101, 109, 112, 108, 97, 116, 101, 61, 0
L_str_54:
    .byte 47, 115, 114, 99, 0
L_str_55:
    .byte 119, 111, 110, 32, 110, 101, 119, 32, 101, 114, 114, 111, 114, 58, 32, 102, 97, 105, 108, 101, 100, 32, 116, 111, 32, 99, 114, 101, 97, 116, 101, 32, 112, 114, 111, 106, 101, 99, 116, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121, 0
L_str_56:
    .byte 47, 119, 111, 110, 46, 116, 111, 109, 108, 0
L_str_57:
    .byte 91, 112, 97, 99, 107, 97, 103, 101, 93, 10, 110, 97, 109, 101, 32, 61, 32, 34, 0
L_str_58:
    .byte 34, 10, 118, 101, 114, 115, 105, 111, 110, 32, 61, 32, 34, 48, 46, 49, 46, 48, 34, 10, 101, 100, 105, 116, 105, 111, 110, 32, 61, 32, 34, 50, 48, 50, 54, 34, 10, 10, 91, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 93, 10, 97, 108, 108, 111, 119, 32, 61, 32, 91, 34, 105, 111, 34, 93, 10, 0
L_str_59:
    .byte 47, 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_60:
    .byte 99, 45, 102, 102, 105, 0
L_str_61:
    .byte 35, 105, 109, 112, 111, 114, 116, 32, 60, 119, 111, 110, 95, 114, 116, 46, 104, 62, 10, 10, 102, 110, 32, 109, 97, 105, 110, 40, 41, 32, 45, 62, 32, 105, 54, 52, 58, 10, 32, 32, 32, 32, 118, 97, 114, 32, 116, 115, 58, 32, 105, 54, 52, 32, 61, 32, 48, 10, 32, 32, 32, 32, 117, 110, 115, 97, 102, 101, 58, 10, 32, 32, 32, 32, 32, 32, 32, 32, 116, 115, 32, 61, 32, 119, 111, 110, 95, 114, 116, 58, 58, 119, 111, 110, 95, 114, 116, 95, 116, 105, 109, 101, 95, 109, 111, 110, 111, 116, 111, 110, 105, 99, 95, 110, 115, 40, 41, 10, 32, 32, 32, 32, 112, 114, 105, 110, 116, 108, 110, 40, 116, 115, 41, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 48, 10, 0
L_str_62:
    .byte 116, 101, 115, 116, 97, 98, 108, 101, 0
L_str_63:
    .byte 102, 110, 32, 97, 100, 100, 40, 97, 58, 32, 105, 54, 52, 44, 32, 98, 58, 32, 105, 54, 52, 41, 32, 45, 62, 32, 105, 54, 52, 58, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 97, 32, 43, 32, 98, 10, 10, 102, 110, 32, 109, 97, 105, 110, 40, 41, 32, 45, 62, 32, 105, 54, 52, 58, 10, 32, 32, 32, 32, 105, 102, 32, 97, 100, 100, 40, 50, 48, 44, 32, 50, 50, 41, 32, 33, 61, 32, 52, 50, 58, 10, 32, 32, 32, 32, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 49, 10, 32, 32, 32, 32, 112, 114, 105, 110, 116, 108, 110, 40, 34, 111, 107, 34, 41, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 48, 10, 0
L_str_64:
    .byte 108, 105, 98, 0
L_str_65:
    .byte 112, 117, 98, 32, 102, 110, 32, 100, 111, 117, 98, 108, 101, 95, 118, 97, 108, 40, 120, 58, 32, 105, 54, 52, 41, 32, 45, 62, 32, 105, 54, 52, 58, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 120, 32, 42, 32, 50, 10, 10, 102, 110, 32, 109, 97, 105, 110, 40, 41, 32, 45, 62, 32, 105, 54, 52, 58, 10, 32, 32, 32, 32, 112, 114, 105, 110, 116, 108, 110, 40, 100, 111, 117, 98, 108, 101, 95, 118, 97, 108, 40, 50, 49, 41, 41, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 48, 10, 0
L_str_66:
    .byte 102, 110, 32, 109, 97, 105, 110, 40, 41, 32, 45, 62, 32, 105, 54, 52, 58, 10, 32, 32, 32, 32, 112, 114, 105, 110, 116, 108, 110, 40, 34, 72, 101, 108, 108, 111, 32, 102, 114, 111, 109, 32, 87, 79, 78, 32, 118, 50, 46, 54, 33, 34, 41, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 48, 10, 0
L_str_67:
    .byte 47, 65, 71, 69, 78, 84, 83, 46, 109, 100, 0
L_str_68:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_69:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 110, 101, 119, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 112, 114, 111, 106, 101, 99, 116, 34, 58, 34, 0
L_str_70:
    .byte 34, 44, 34, 116, 101, 109, 112, 108, 97, 116, 101, 34, 58, 34, 0
L_str_71:
    .byte 34, 0
L_str_72:
    .byte 67, 114, 101, 97, 116, 101, 100, 32, 87, 79, 78, 32, 112, 114, 111, 106, 101, 99, 116, 32, 96, 0
L_str_73:
    .byte 96, 32, 40, 116, 101, 109, 112, 108, 97, 116, 101, 61, 0
L_str_74:
    .byte 41, 0
L_str_75:
    .byte 45, 0
L_str_76:
    .byte 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_77:
    .byte 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_78:
    .byte 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_79:
    .byte 119, 111, 110, 95, 114, 117, 110, 95, 0
L_str_80:
    .byte 98, 117, 105, 108, 100, 0
L_str_81:
    .byte 45, 111, 0
L_str_82:
    .byte 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_83:
    .byte 102, 110, 32, 109, 97, 105, 110, 40, 0
L_str_84:
    .byte 102, 110, 32, 116, 101, 115, 116, 95, 0
L_str_85:
    .byte 112, 117, 98, 32, 102, 110, 32, 116, 101, 115, 116, 95, 0
L_str_86:
    .byte 32, 32, 32, 32, 0
L_str_87:
    .byte 40, 41, 10, 32, 32, 32, 32, 112, 114, 105, 110, 116, 108, 110, 40, 34, 91, 80, 65, 83, 83, 93, 32, 0
L_str_88:
    .byte 34, 41, 10, 0
L_str_89:
    .byte 10, 102, 110, 32, 109, 97, 105, 110, 40, 41, 32, 45, 62, 32, 105, 54, 52, 58, 10, 0
L_str_90:
    .byte 32, 32, 32, 32, 112, 114, 105, 110, 116, 108, 110, 40, 34, 119, 111, 110, 32, 116, 101, 115, 116, 58, 32, 0
L_str_91:
    .byte 32, 112, 97, 115, 115, 101, 100, 44, 32, 48, 32, 102, 97, 105, 108, 101, 100, 34, 41, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 48, 10, 0
L_str_92:
    .byte 119, 111, 110, 95, 116, 101, 115, 116, 95, 0
L_str_93:
    .byte 46, 119, 111, 110, 0
L_str_94:
    .byte 119, 111, 110, 95, 116, 101, 115, 116, 95, 98, 105, 110, 95, 0
L_str_95:
    .byte 98, 117, 105, 108, 100, 0
L_str_96:
    .byte 45, 111, 0
L_str_97:
    .byte 32, 32, 32, 32, 0
L_str_98:
    .byte 45, 45, 99, 104, 101, 99, 107, 0
L_str_99:
    .byte 45, 45, 0
L_str_100:
    .byte 119, 111, 110, 32, 102, 109, 116, 32, 101, 114, 114, 111, 114, 58, 32, 109, 105, 115, 115, 105, 110, 103, 32, 102, 105, 108, 101, 32, 112, 97, 116, 104, 0
L_str_101:
    .byte 119, 111, 110, 32, 102, 109, 116, 58, 32, 79, 75, 32, 40, 0
L_str_102:
    .byte 41, 0
L_str_103:
    .byte 119, 111, 110, 32, 102, 109, 116, 58, 32, 78, 69, 69, 68, 83, 32, 70, 79, 82, 77, 65, 84, 32, 40, 0
L_str_104:
    .byte 41, 0
L_str_105:
    .byte 119, 111, 110, 32, 102, 109, 116, 58, 32, 102, 111, 114, 109, 97, 116, 116, 101, 100, 32, 0
L_str_106:
    .byte 87, 79, 78, 45, 83, 69, 67, 45, 48, 48, 49, 0
L_str_107:
    .byte 70, 111, 114, 101, 105, 103, 110, 32, 67, 47, 70, 70, 73, 32, 99, 97, 108, 108, 32, 111, 117, 116, 115, 105, 100, 101, 32, 101, 120, 112, 108, 105, 99, 105, 116, 32, 117, 110, 115, 97, 102, 101, 32, 98, 108, 111, 99, 107, 0
L_str_108:
    .byte 87, 79, 78, 45, 67, 65, 80, 45, 48, 48, 49, 0
L_str_109:
    .byte 85, 110, 97, 117, 116, 104, 111, 114, 105, 122, 101, 100, 32, 99, 97, 112, 97, 98, 105, 108, 105, 116, 121, 32, 117, 115, 97, 103, 101, 32, 98, 108, 111, 99, 107, 101, 100, 32, 98, 121, 32, 45, 45, 100, 101, 110, 121, 45, 99, 97, 112, 32, 112, 111, 108, 105, 99, 121, 0
L_str_110:
    .byte 87, 79, 78, 45, 66, 69, 45, 48, 48, 49, 0
L_str_111:
    .byte 67, 111, 110, 115, 116, 114, 117, 99, 116, 32, 110, 111, 116, 32, 121, 101, 116, 32, 115, 117, 112, 112, 111, 114, 116, 101, 100, 32, 111, 110, 32, 101, 120, 112, 101, 114, 105, 109, 101, 110, 116, 97, 108, 32, 76, 76, 86, 77, 47, 81, 66, 69, 32, 98, 97, 99, 107, 101, 110, 100, 32, 40, 117, 115, 101, 32, 45, 45, 98, 97, 99, 107, 101, 110, 100, 61, 99, 49, 49, 41, 0
L_str_112:
    .byte 87, 79, 78, 45, 77, 69, 77, 45, 48, 48, 49, 0
L_str_113:
    .byte 85, 115, 101, 32, 111, 102, 32, 109, 111, 118, 101, 100, 32, 118, 97, 108, 117, 101, 0
L_str_114:
    .byte 87, 79, 78, 45, 77, 69, 77, 45, 48, 48, 51, 0
L_str_115:
    .byte 68, 97, 110, 103, 108, 105, 110, 103, 32, 114, 101, 102, 101, 114, 101, 110, 99, 101, 32, 101, 115, 99, 97, 112, 101, 32, 97, 99, 114, 111, 115, 115, 32, 115, 99, 111, 112, 101, 32, 98, 111, 117, 110, 100, 97, 114, 121, 0
L_str_116:
    .byte 87, 79, 78, 45, 77, 69, 77, 45, 48, 48, 53, 0
L_str_117:
    .byte 79, 118, 101, 114, 108, 97, 112, 112, 105, 110, 103, 32, 109, 117, 116, 97, 98, 108, 101, 32, 98, 111, 114, 114, 111, 119, 115, 32, 105, 110, 32, 115, 105, 110, 103, 108, 101, 32, 101, 120, 112, 114, 101, 115, 115, 105, 111, 110, 0
L_str_118:
    .byte 87, 79, 78, 45, 67, 79, 78, 45, 48, 48, 49, 0
L_str_119:
    .byte 78, 111, 110, 45, 83, 121, 110, 99, 32, 118, 97, 108, 117, 101, 32, 99, 97, 112, 116, 117, 114, 101, 100, 32, 97, 99, 114, 111, 115, 115, 32, 99, 111, 110, 99, 117, 114, 114, 101, 110, 116, 32, 115, 112, 97, 119, 110, 0
L_str_120:
    .byte 87, 79, 78, 45, 78, 65, 77, 45, 48, 48, 49, 0
L_str_121:
    .byte 85, 110, 100, 101, 102, 105, 110, 101, 100, 32, 105, 100, 101, 110, 116, 105, 102, 105, 101, 114, 32, 111, 114, 32, 117, 110, 114, 101, 115, 111, 108, 118, 101, 100, 32, 115, 121, 109, 98, 111, 108, 0
L_str_122:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 49, 0
L_str_123:
    .byte 84, 121, 112, 101, 32, 109, 105, 115, 109, 97, 116, 99, 104, 32, 105, 110, 32, 97, 115, 115, 105, 103, 110, 109, 101, 110, 116, 44, 32, 99, 97, 108, 108, 44, 32, 111, 114, 32, 114, 101, 116, 117, 114, 110, 0
L_str_124:
    .byte 87, 79, 78, 45, 83, 89, 78, 45, 48, 48, 49, 0
L_str_125:
    .byte 83, 121, 110, 116, 97, 120, 32, 111, 114, 32, 105, 110, 100, 101, 110, 116, 97, 116, 105, 111, 110, 32, 101, 114, 114, 111, 114, 0
L_str_126:
    .byte 87, 79, 78, 45, 78, 65, 77, 45, 48, 48, 50, 0
L_str_127:
    .byte 68, 117, 112, 108, 105, 99, 97, 116, 101, 32, 100, 101, 99, 108, 97, 114, 97, 116, 105, 111, 110, 32, 105, 110, 32, 116, 104, 101, 32, 115, 97, 109, 101, 32, 115, 99, 111, 112, 101, 0
L_str_128:
    .byte 87, 79, 78, 45, 78, 65, 77, 45, 48, 48, 51, 0
L_str_129:
    .byte 85, 110, 114, 101, 115, 111, 108, 118, 101, 100, 32, 109, 111, 100, 117, 108, 101, 32, 111, 114, 32, 105, 109, 112, 111, 114, 116, 32, 112, 97, 116, 104, 0
L_str_130:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 50, 0
L_str_131:
    .byte 73, 110, 118, 97, 108, 105, 100, 32, 111, 112, 101, 114, 97, 116, 105, 111, 110, 44, 32, 99, 97, 115, 116, 44, 32, 111, 114, 32, 105, 110, 100, 101, 120, 105, 110, 103, 32, 111, 110, 32, 116, 104, 105, 115, 32, 116, 121, 112, 101, 0
L_str_132:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 51, 0
L_str_133:
    .byte 78, 111, 110, 45, 117, 110, 105, 116, 32, 102, 117, 110, 99, 116, 105, 111, 110, 32, 109, 97, 121, 32, 114, 101, 97, 99, 104, 32, 101, 110, 100, 32, 119, 105, 116, 104, 111, 117, 116, 32, 114, 101, 116, 117, 114, 110, 105, 110, 103, 32, 97, 32, 118, 97, 108, 117, 101, 0
L_str_134:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 53, 0
L_str_135:
    .byte 82, 101, 99, 117, 114, 115, 105, 118, 101, 32, 118, 97, 108, 117, 101, 32, 115, 116, 114, 117, 99, 116, 32, 104, 97, 115, 32, 105, 110, 102, 105, 110, 105, 116, 101, 32, 115, 105, 122, 101, 0
L_str_136:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 49, 0
L_str_137:
    .byte 85, 110, 107, 110, 111, 119, 110, 32, 115, 116, 114, 117, 99, 116, 32, 102, 105, 101, 108, 100, 32, 111, 114, 32, 101, 110, 117, 109, 32, 118, 97, 114, 105, 97, 110, 116, 0
L_str_138:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 50, 0
L_str_139:
    .byte 77, 105, 115, 115, 105, 110, 103, 32, 114, 101, 113, 117, 105, 114, 101, 100, 32, 102, 105, 101, 108, 100, 32, 105, 110, 32, 115, 116, 114, 117, 99, 116, 32, 108, 105, 116, 101, 114, 97, 108, 0
L_str_140:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 51, 0
L_str_141:
    .byte 68, 117, 112, 108, 105, 99, 97, 116, 101, 32, 102, 105, 101, 108, 100, 32, 105, 110, 105, 116, 105, 97, 108, 105, 122, 101, 114, 32, 105, 110, 32, 115, 116, 114, 117, 99, 116, 32, 108, 105, 116, 101, 114, 97, 108, 0
L_str_142:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 52, 0
L_str_143:
    .byte 67, 97, 110, 110, 111, 116, 32, 109, 117, 116, 97, 116, 101, 32, 105, 109, 109, 117, 116, 97, 98, 108, 101, 32, 115, 116, 114, 117, 99, 116, 32, 102, 105, 101, 108, 100, 0
L_str_144:
    .byte 87, 79, 78, 45, 77, 65, 84, 45, 48, 48, 49, 0
L_str_145:
    .byte 78, 111, 110, 45, 101, 120, 104, 97, 117, 115, 116, 105, 118, 101, 32, 109, 97, 116, 99, 104, 32, 101, 120, 112, 114, 101, 115, 115, 105, 111, 110, 0
L_str_146:
    .byte 87, 79, 78, 45, 77, 65, 84, 45, 48, 48, 51, 0
L_str_147:
    .byte 73, 110, 99, 111, 109, 112, 97, 116, 105, 98, 108, 101, 32, 116, 121, 112, 101, 115, 32, 97, 99, 114, 111, 115, 115, 32, 109, 97, 116, 99, 104, 32, 97, 114, 109, 115, 0
L_str_148:
    .byte 87, 79, 78, 45, 84, 82, 84, 45, 48, 48, 49, 0
L_str_149:
    .byte 68, 117, 112, 108, 105, 99, 97, 116, 101, 32, 116, 114, 97, 105, 116, 32, 105, 109, 112, 108, 101, 109, 101, 110, 116, 97, 116, 105, 111, 110, 32, 40, 99, 111, 104, 101, 114, 101, 110, 99, 101, 32, 118, 105, 111, 108, 97, 116, 105, 111, 110, 41, 0
L_str_150:
    .byte 87, 79, 78, 45, 84, 82, 84, 45, 48, 48, 50, 0
L_str_151:
    .byte 77, 105, 115, 115, 105, 110, 103, 32, 114, 101, 113, 117, 105, 114, 101, 100, 32, 109, 101, 116, 104, 111, 100, 32, 105, 110, 32, 116, 114, 97, 105, 116, 32, 105, 109, 112, 108, 101, 109, 101, 110, 116, 97, 116, 105, 111, 110, 0
L_str_152:
    .byte 87, 79, 78, 45, 84, 82, 84, 45, 48, 48, 51, 0
L_str_153:
    .byte 84, 121, 112, 101, 32, 97, 114, 103, 117, 109, 101, 110, 116, 32, 100, 111, 101, 115, 32, 110, 111, 116, 32, 115, 97, 116, 105, 115, 102, 121, 32, 103, 101, 110, 101, 114, 105, 99, 32, 116, 114, 97, 105, 116, 32, 98, 111, 117, 110, 100, 0
L_str_154:
    .byte 87, 79, 78, 45, 77, 85, 84, 45, 48, 48, 49, 0
L_str_155:
    .byte 67, 97, 110, 110, 111, 116, 32, 97, 115, 115, 105, 103, 110, 32, 116, 111, 32, 105, 109, 109, 117, 116, 97, 98, 108, 101, 32, 108, 101, 116, 32, 98, 105, 110, 100, 105, 110, 103, 0
L_str_156:
    .byte 87, 79, 78, 45, 77, 85, 84, 45, 48, 48, 50, 0
L_str_157:
    .byte 67, 97, 110, 110, 111, 116, 32, 109, 117, 116, 97, 116, 101, 32, 116, 104, 114, 111, 117, 103, 104, 32, 115, 104, 97, 114, 101, 100, 32, 114, 101, 102, 101, 114, 101, 110, 99, 101, 32, 38, 84, 0
L_str_158:
    .byte 87, 79, 78, 45, 71, 69, 78, 45, 48, 48, 50, 0
L_str_159:
    .byte 85, 110, 115, 117, 112, 112, 111, 114, 116, 101, 100, 32, 108, 111, 119, 101, 114, 105, 110, 103, 32, 111, 114, 32, 105, 110, 118, 97, 108, 105, 100, 32, 101, 110, 116, 114, 121, 32, 115, 105, 103, 110, 97, 116, 117, 114, 101, 0
L_str_160:
    .byte 85, 110, 107, 110, 111, 119, 110, 32, 100, 105, 97, 103, 110, 111, 115, 116, 105, 99, 32, 99, 111, 100, 101, 0
L_str_161:
    .byte 87, 79, 78, 45, 83, 69, 67, 45, 48, 48, 49, 0
L_str_162:
    .byte 87, 114, 97, 112, 32, 116, 104, 101, 32, 67, 47, 70, 70, 73, 32, 99, 97, 108, 108, 32, 105, 110, 115, 105, 100, 101, 32, 97, 110, 32, 101, 120, 112, 108, 105, 99, 105, 116, 32, 96, 117, 110, 115, 97, 102, 101, 58, 96, 32, 98, 108, 111, 99, 107, 32, 97, 110, 100, 32, 118, 101, 114, 105, 102, 121, 32, 112, 111, 105, 110, 116, 101, 114, 32, 98, 111, 117, 110, 100, 115, 46, 0
L_str_163:
    .byte 87, 79, 78, 45, 77, 69, 77, 45, 48, 48, 49, 0
L_str_164:
    .byte 66, 111, 114, 114, 111, 119, 32, 119, 105, 116, 104, 32, 96, 38, 120, 96, 32, 105, 110, 115, 116, 101, 97, 100, 32, 111, 102, 32, 109, 111, 118, 105, 110, 103, 44, 32, 111, 114, 32, 99, 108, 111, 110, 101, 32, 101, 120, 112, 108, 105, 99, 105, 116, 108, 121, 32, 98, 101, 102, 111, 114, 101, 32, 114, 101, 117, 115, 105, 110, 103, 46, 0
L_str_165:
    .byte 87, 79, 78, 45, 77, 69, 77, 45, 48, 48, 51, 0
L_str_166:
    .byte 82, 101, 116, 117, 114, 110, 32, 97, 110, 32, 111, 119, 110, 101, 100, 32, 118, 97, 108, 117, 101, 32, 105, 110, 115, 116, 101, 97, 100, 32, 111, 102, 32, 114, 101, 116, 117, 114, 110, 105, 110, 103, 32, 97, 32, 114, 101, 102, 101, 114, 101, 110, 99, 101, 32, 116, 111, 32, 97, 32, 108, 111, 99, 97, 108, 32, 118, 97, 114, 105, 97, 98, 108, 101, 46, 0
L_str_167:
    .byte 87, 79, 78, 45, 77, 69, 77, 45, 48, 48, 53, 0
L_str_168:
    .byte 66, 105, 110, 100, 32, 105, 110, 116, 101, 114, 109, 101, 100, 105, 97, 116, 101, 32, 114, 101, 115, 117, 108, 116, 115, 32, 116, 111, 32, 115, 101, 112, 97, 114, 97, 116, 101, 32, 96, 108, 101, 116, 96, 32, 115, 116, 97, 116, 101, 109, 101, 110, 116, 115, 32, 115, 111, 32, 96, 38, 109, 117, 116, 96, 32, 98, 111, 114, 114, 111, 119, 115, 32, 100, 111, 32, 110, 111, 116, 32, 111, 118, 101, 114, 108, 97, 112, 46, 0
L_str_169:
    .byte 87, 79, 78, 45, 67, 79, 78, 45, 48, 48, 49, 0
L_str_170:
    .byte 87, 114, 97, 112, 32, 115, 104, 97, 114, 101, 100, 32, 109, 117, 116, 97, 98, 108, 101, 32, 115, 116, 97, 116, 101, 32, 105, 110, 32, 96, 65, 114, 99, 91, 77, 117, 116, 101, 120, 91, 84, 93, 93, 96, 32, 111, 114, 32, 99, 111, 109, 109, 117, 110, 105, 99, 97, 116, 101, 32, 111, 118, 101, 114, 32, 96, 67, 104, 97, 110, 110, 101, 108, 91, 84, 93, 96, 46, 0
L_str_171:
    .byte 87, 79, 78, 45, 78, 65, 77, 45, 48, 48, 49, 0
L_str_172:
    .byte 68, 101, 99, 108, 97, 114, 101, 32, 116, 104, 101, 32, 98, 105, 110, 100, 105, 110, 103, 32, 119, 105, 116, 104, 32, 96, 108, 101, 116, 96, 32, 47, 32, 96, 118, 97, 114, 96, 32, 111, 114, 32, 97, 100, 100, 32, 116, 104, 101, 32, 109, 105, 115, 115, 105, 110, 103, 32, 96, 105, 109, 112, 111, 114, 116, 96, 46, 0
L_str_173:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 49, 0
L_str_174:
    .byte 65, 108, 105, 103, 110, 32, 101, 120, 112, 114, 101, 115, 115, 105, 111, 110, 32, 116, 121, 112, 101, 115, 32, 111, 114, 32, 99, 97, 115, 116, 32, 101, 120, 112, 108, 105, 99, 105, 116, 108, 121, 32, 117, 115, 105, 110, 103, 32, 96, 97, 115, 96, 46, 0
L_str_175:
    .byte 87, 79, 78, 45, 83, 89, 78, 45, 48, 48, 49, 0
L_str_176:
    .byte 67, 104, 101, 99, 107, 32, 52, 45, 115, 112, 97, 99, 101, 32, 105, 110, 100, 101, 110, 116, 97, 116, 105, 111, 110, 44, 32, 116, 114, 97, 105, 108, 105, 110, 103, 32, 96, 58, 96, 32, 97, 102, 116, 101, 114, 32, 104, 101, 97, 100, 101, 114, 115, 44, 32, 97, 110, 100, 32, 98, 97, 108, 97, 110, 99, 101, 100, 32, 100, 101, 108, 105, 109, 105, 116, 101, 114, 115, 46, 0
L_str_177:
    .byte 87, 79, 78, 45, 78, 65, 77, 45, 48, 48, 50, 0
L_str_178:
    .byte 82, 101, 110, 97, 109, 101, 32, 111, 110, 101, 32, 111, 102, 32, 116, 104, 101, 32, 99, 111, 110, 102, 108, 105, 99, 116, 105, 110, 103, 32, 98, 105, 110, 100, 105, 110, 103, 115, 44, 32, 112, 97, 114, 97, 109, 101, 116, 101, 114, 115, 44, 32, 111, 114, 32, 116, 111, 112, 45, 108, 101, 118, 101, 108, 32, 100, 101, 99, 108, 97, 114, 97, 116, 105, 111, 110, 115, 46, 0
L_str_179:
    .byte 87, 79, 78, 45, 78, 65, 77, 45, 48, 48, 51, 0
L_str_180:
    .byte 86, 101, 114, 105, 102, 121, 32, 116, 104, 101, 32, 109, 111, 100, 117, 108, 101, 32, 112, 97, 116, 104, 32, 101, 120, 105, 115, 116, 115, 32, 117, 110, 100, 101, 114, 32, 96, 115, 116, 100, 47, 96, 32, 111, 114, 32, 121, 111, 117, 114, 32, 112, 114, 111, 106, 101, 99, 116, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121, 46, 0
L_str_181:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 50, 0
L_str_182:
    .byte 85, 115, 101, 32, 97, 32, 99, 111, 109, 112, 97, 116, 105, 98, 108, 101, 32, 111, 112, 101, 114, 97, 116, 111, 114, 47, 99, 97, 115, 116, 44, 32, 111, 114, 32, 96, 46, 103, 101, 116, 40, 105, 41, 96, 32, 102, 111, 114, 32, 96, 86, 101, 99, 91, 84, 93, 96, 32, 105, 110, 115, 116, 101, 97, 100, 32, 111, 102, 32, 96, 118, 91, 105, 93, 96, 46, 0
L_str_183:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 51, 0
L_str_184:
    .byte 65, 100, 100, 32, 97, 110, 32, 101, 120, 112, 108, 105, 99, 105, 116, 32, 96, 114, 101, 116, 117, 114, 110, 32, 60, 118, 97, 108, 117, 101, 62, 96, 32, 111, 110, 32, 101, 118, 101, 114, 121, 32, 98, 114, 97, 110, 99, 104, 32, 111, 102, 32, 116, 104, 101, 32, 102, 117, 110, 99, 116, 105, 111, 110, 46, 0
L_str_185:
    .byte 87, 79, 78, 45, 84, 89, 80, 45, 48, 48, 53, 0
L_str_186:
    .byte 66, 114, 101, 97, 107, 32, 116, 104, 101, 32, 114, 101, 99, 117, 114, 115, 105, 118, 101, 32, 118, 97, 108, 117, 101, 32, 99, 121, 99, 108, 101, 32, 117, 115, 105, 110, 103, 32, 97, 32, 114, 97, 119, 32, 112, 111, 105, 110, 116, 101, 114, 32, 111, 114, 32, 104, 101, 97, 112, 32, 105, 110, 100, 105, 114, 101, 99, 116, 105, 111, 110, 46, 0
L_str_187:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 49, 0
L_str_188:
    .byte 67, 104, 101, 99, 107, 32, 116, 104, 101, 32, 102, 105, 101, 108, 100, 32, 111, 114, 32, 101, 110, 117, 109, 32, 118, 97, 114, 105, 97, 110, 116, 32, 115, 112, 101, 108, 108, 105, 110, 103, 32, 97, 103, 97, 105, 110, 115, 116, 32, 116, 104, 101, 32, 115, 116, 114, 117, 99, 116, 47, 101, 110, 117, 109, 32, 100, 101, 102, 105, 110, 105, 116, 105, 111, 110, 46, 0
L_str_189:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 50, 0
L_str_190:
    .byte 83, 117, 112, 112, 108, 121, 32, 118, 97, 108, 117, 101, 115, 32, 102, 111, 114, 32, 101, 118, 101, 114, 121, 32, 102, 105, 101, 108, 100, 32, 100, 101, 99, 108, 97, 114, 101, 100, 32, 105, 110, 32, 116, 104, 101, 32, 115, 116, 114, 117, 99, 116, 46, 0
L_str_191:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 51, 0
L_str_192:
    .byte 82, 101, 109, 111, 118, 101, 32, 116, 104, 101, 32, 100, 117, 112, 108, 105, 99, 97, 116, 101, 32, 102, 105, 101, 108, 100, 32, 101, 110, 116, 114, 121, 32, 102, 114, 111, 109, 32, 116, 104, 101, 32, 115, 116, 114, 117, 99, 116, 32, 108, 105, 116, 101, 114, 97, 108, 46, 0
L_str_193:
    .byte 87, 79, 78, 45, 65, 68, 84, 45, 48, 48, 52, 0
L_str_194:
    .byte 77, 97, 114, 107, 32, 116, 104, 101, 32, 115, 116, 114, 117, 99, 116, 32, 102, 105, 101, 108, 100, 32, 119, 105, 116, 104, 32, 96, 118, 97, 114, 96, 32, 116, 111, 32, 112, 101, 114, 109, 105, 116, 32, 105, 110, 45, 112, 108, 97, 99, 101, 32, 109, 117, 116, 97, 116, 105, 111, 110, 46, 0
L_str_195:
    .byte 87, 79, 78, 45, 77, 65, 84, 45, 48, 48, 49, 0
L_str_196:
    .byte 67, 111, 118, 101, 114, 32, 101, 118, 101, 114, 121, 32, 101, 110, 117, 109, 32, 118, 97, 114, 105, 97, 110, 116, 32, 101, 120, 112, 108, 105, 99, 105, 116, 108, 121, 32, 111, 114, 32, 97, 100, 100, 32, 97, 32, 119, 105, 108, 100, 99, 97, 114, 100, 32, 96, 95, 32, 61, 62, 32, 46, 46, 46, 96, 32, 97, 114, 109, 46, 0
L_str_197:
    .byte 87, 79, 78, 45, 77, 65, 84, 45, 48, 48, 51, 0
L_str_198:
    .byte 69, 110, 115, 117, 114, 101, 32, 97, 108, 108, 32, 97, 114, 109, 115, 32, 111, 102, 32, 97, 32, 118, 97, 108, 117, 101, 45, 112, 114, 111, 100, 117, 99, 105, 110, 103, 32, 96, 109, 97, 116, 99, 104, 96, 32, 101, 118, 97, 108, 117, 97, 116, 101, 32, 116, 111, 32, 116, 104, 101, 32, 115, 97, 109, 101, 32, 116, 121, 112, 101, 46, 0
L_str_199:
    .byte 87, 79, 78, 45, 84, 82, 84, 45, 48, 48, 49, 0
L_str_200:
    .byte 82, 101, 109, 111, 118, 101, 32, 116, 104, 101, 32, 100, 117, 112, 108, 105, 99, 97, 116, 101, 32, 96, 105, 109, 112, 108, 32, 84, 114, 97, 105, 116, 32, 102, 111, 114, 32, 84, 121, 112, 101, 96, 32, 98, 108, 111, 99, 107, 46, 0
L_str_201:
    .byte 87, 79, 78, 45, 84, 82, 84, 45, 48, 48, 50, 0
L_str_202:
    .byte 73, 109, 112, 108, 101, 109, 101, 110, 116, 32, 101, 118, 101, 114, 121, 32, 114, 101, 113, 117, 105, 114, 101, 100, 32, 109, 101, 116, 104, 111, 100, 32, 100, 101, 99, 108, 97, 114, 101, 100, 32, 105, 110, 32, 116, 104, 101, 32, 96, 116, 114, 97, 105, 116, 96, 32, 100, 101, 102, 105, 110, 105, 116, 105, 111, 110, 46, 0
L_str_203:
    .byte 87, 79, 78, 45, 84, 82, 84, 45, 48, 48, 51, 0
L_str_204:
    .byte 65, 100, 100, 32, 96, 105, 109, 112, 108, 32, 84, 114, 97, 105, 116, 32, 102, 111, 114, 32, 84, 121, 112, 101, 58, 96, 32, 102, 111, 114, 32, 116, 104, 101, 32, 99, 111, 110, 99, 114, 101, 116, 101, 32, 116, 121, 112, 101, 32, 112, 97, 115, 115, 101, 100, 32, 116, 111, 32, 116, 104, 101, 32, 103, 101, 110, 101, 114, 105, 99, 32, 102, 117, 110, 99, 116, 105, 111, 110, 46, 0
L_str_205:
    .byte 87, 79, 78, 45, 77, 85, 84, 45, 48, 48, 49, 0
L_str_206:
    .byte 67, 104, 97, 110, 103, 101, 32, 96, 108, 101, 116, 96, 32, 116, 111, 32, 96, 118, 97, 114, 96, 32, 105, 102, 32, 116, 104, 101, 32, 98, 105, 110, 100, 105, 110, 103, 32, 110, 101, 101, 100, 115, 32, 116, 111, 32, 98, 101, 32, 114, 101, 97, 115, 115, 105, 103, 110, 101, 100, 46, 0
L_str_207:
    .byte 87, 79, 78, 45, 77, 85, 84, 45, 48, 48, 50, 0
L_str_208:
    .byte 65, 99, 99, 101, 112, 116, 32, 96, 38, 109, 117, 116, 32, 84, 96, 32, 105, 110, 115, 116, 101, 97, 100, 32, 111, 102, 32, 96, 38, 84, 96, 32, 119, 104, 101, 110, 32, 109, 117, 116, 97, 116, 105, 110, 103, 32, 102, 105, 101, 108, 100, 115, 32, 111, 114, 32, 100, 101, 114, 101, 102, 101, 114, 101, 110, 99, 101, 100, 32, 118, 97, 108, 117, 101, 115, 46, 0
L_str_209:
    .byte 87, 79, 78, 45, 71, 69, 78, 45, 48, 48, 50, 0
L_str_210:
    .byte 69, 110, 115, 117, 114, 101, 32, 96, 102, 110, 32, 109, 97, 105, 110, 40, 41, 96, 32, 116, 97, 107, 101, 115, 32, 48, 32, 112, 97, 114, 97, 109, 101, 116, 101, 114, 115, 32, 97, 110, 100, 32, 117, 115, 101, 115, 32, 112, 111, 114, 116, 97, 98, 108, 101, 32, 67, 49, 49, 45, 108, 111, 119, 101, 114, 97, 98, 108, 101, 32, 116, 121, 112, 101, 115, 46, 0
L_str_211:
    .byte 82, 117, 110, 32, 96, 119, 111, 110, 32, 99, 104, 101, 99, 107, 32, 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 96, 32, 116, 111, 32, 105, 110, 115, 112, 101, 99, 116, 32, 116, 104, 101, 32, 102, 117, 108, 108, 32, 100, 105, 97, 103, 110, 111, 115, 116, 105, 99, 46, 0
L_str_212:
    .byte 119, 111, 110, 32, 101, 120, 112, 108, 97, 105, 110, 32, 101, 114, 114, 111, 114, 58, 32, 109, 105, 115, 115, 105, 110, 103, 32, 100, 105, 97, 103, 110, 111, 115, 116, 105, 99, 32, 99, 111, 100, 101, 0
L_str_213:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_214:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 101, 120, 112, 108, 97, 105, 110, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 99, 111, 100, 101, 34, 58, 34, 0
L_str_215:
    .byte 34, 44, 34, 116, 105, 116, 108, 101, 34, 58, 34, 0
L_str_216:
    .byte 34, 44, 34, 102, 105, 120, 34, 58, 34, 0
L_str_217:
    .byte 34, 0
L_str_218:
    .byte 58, 32, 0
L_str_219:
    .byte 70, 105, 120, 58, 32, 0
L_str_220:
    .byte 34, 0
L_str_221:
    .byte 34, 58, 0
L_str_222:
    .byte 34, 0
L_str_223:
    .byte 34, 58, 0
L_str_224:
    .byte 108, 101, 116, 32, 0
L_str_225:
    .byte 118, 97, 114, 32, 0
L_str_226:
    .byte 58, 32, 105, 54, 52, 32, 61, 32, 48, 10, 0
L_str_227:
    .byte 117, 110, 115, 97, 102, 101, 58, 10, 0
L_str_228:
    .byte 117, 110, 115, 97, 102, 101, 58, 10, 0
L_str_229:
    .byte 32, 32, 32, 32, 0
L_str_230:
    .byte 45, 45, 97, 112, 112, 108, 121, 0
L_str_231:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_232:
    .byte 45, 45, 0
L_str_233:
    .byte 119, 111, 110, 32, 102, 105, 120, 32, 101, 114, 114, 111, 114, 58, 32, 109, 105, 115, 115, 105, 110, 103, 32, 102, 105, 108, 101, 32, 112, 97, 116, 104, 0
L_str_234:
    .byte 99, 104, 101, 99, 107, 0
L_str_235:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_236:
    .byte 123, 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 102, 105, 120, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 97, 112, 112, 108, 105, 101, 100, 34, 58, 102, 97, 108, 115, 101, 44, 34, 118, 101, 114, 105, 102, 105, 101, 100, 34, 58, 116, 114, 117, 101, 44, 34, 102, 105, 120, 101, 115, 34, 58, 91, 93, 125, 0
L_str_237:
    .byte 119, 111, 110, 32, 102, 105, 120, 58, 32, 110, 111, 32, 100, 105, 97, 103, 110, 111, 115, 116, 105, 99, 115, 32, 116, 111, 32, 114, 101, 112, 97, 105, 114, 0
L_str_238:
    .byte 102, 105, 114, 115, 116, 95, 99, 111, 100, 101, 0
L_str_239:
    .byte 102, 105, 114, 115, 116, 95, 108, 105, 110, 101, 0
L_str_240:
    .byte 109, 97, 110, 117, 97, 108, 45, 114, 101, 118, 105, 101, 119, 45, 114, 101, 113, 117, 105, 114, 101, 100, 0
L_str_241:
    .byte 87, 79, 78, 45, 83, 69, 67, 45, 48, 48, 49, 0
L_str_242:
    .byte 119, 114, 97, 112, 45, 102, 102, 105, 45, 99, 97, 108, 108, 45, 105, 110, 45, 117, 110, 115, 97, 102, 101, 0
L_str_243:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 102, 105, 120, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 99, 111, 100, 101, 34, 58, 34, 0
L_str_244:
    .byte 34, 44, 34, 108, 105, 110, 101, 34, 58, 0
L_str_245:
    .byte 44, 34, 97, 99, 116, 105, 111, 110, 34, 58, 34, 0
L_str_246:
    .byte 34, 44, 34, 97, 112, 112, 108, 105, 101, 100, 34, 58, 0
L_str_247:
    .byte 44, 34, 118, 101, 114, 105, 102, 105, 101, 100, 34, 58, 0
L_str_248:
    .byte 119, 111, 110, 32, 102, 105, 120, 58, 32, 99, 111, 100, 101, 61, 0
L_str_249:
    .byte 32, 108, 105, 110, 101, 61, 0
L_str_250:
    .byte 32, 97, 99, 116, 105, 111, 110, 61, 0
L_str_251:
    .byte 32, 97, 112, 112, 108, 105, 101, 100, 61, 0
L_str_252:
    .byte 32, 118, 101, 114, 105, 102, 105, 101, 100, 61, 0
L_str_253:
    .byte 45, 45, 99, 104, 101, 99, 107, 0
L_str_254:
    .byte 46, 0
L_str_255:
    .byte 45, 45, 0
L_str_256:
    .byte 47, 65, 71, 69, 78, 84, 83, 46, 109, 100, 0
L_str_257:
    .byte 119, 111, 110, 32, 97, 103, 101, 110, 116, 45, 114, 117, 108, 101, 115, 58, 32, 79, 75, 32, 40, 0
L_str_258:
    .byte 41, 0
L_str_259:
    .byte 119, 111, 110, 32, 97, 103, 101, 110, 116, 45, 114, 117, 108, 101, 115, 58, 32, 77, 73, 83, 83, 73, 78, 71, 32, 40, 0
L_str_260:
    .byte 41, 0
L_str_261:
    .byte 119, 111, 110, 32, 97, 103, 101, 110, 116, 45, 114, 117, 108, 101, 115, 58, 32, 119, 114, 111, 116, 101, 32, 0
L_str_262:
    .byte 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_263:
    .byte 105, 110, 115, 112, 101, 99, 116, 0
L_str_264:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 99, 111, 110, 116, 101, 120, 116, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 119, 111, 110, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 34, 44, 34, 103, 117, 105, 100, 101, 34, 58, 34, 97, 105, 47, 103, 117, 105, 100, 101, 47, 87, 79, 78, 45, 65, 73, 45, 71, 85, 73, 68, 69, 45, 118, 49, 46, 52, 46, 109, 100, 34, 44, 34, 116, 97, 114, 103, 101, 116, 34, 58, 34, 0
L_str_265:
    .byte 34, 44, 34, 105, 110, 115, 112, 101, 99, 116, 95, 111, 107, 34, 58, 0
L_str_266:
    .byte 44, 34, 102, 101, 97, 116, 117, 114, 101, 115, 34, 58, 91, 34, 115, 101, 108, 102, 45, 104, 111, 115, 116, 101, 100, 45, 99, 49, 49, 34, 44, 34, 109, 111, 110, 111, 109, 111, 114, 112, 104, 105, 122, 101, 100, 45, 103, 101, 110, 101, 114, 105, 99, 115, 34, 44, 34, 108, 105, 102, 111, 45, 100, 114, 111, 112, 34, 44, 34, 99, 108, 111, 115, 117, 114, 101, 115, 34, 44, 34, 115, 99, 111, 112, 101, 45, 115, 112, 97, 119, 110, 34, 44, 34, 115, 116, 100, 45, 106, 115, 111, 110, 45, 104, 116, 116, 112, 45, 102, 115, 45, 116, 105, 109, 101, 45, 114, 97, 110, 100, 34, 44, 34, 115, 113, 108, 105, 116, 101, 45, 108, 105, 98, 99, 117, 114, 108, 34, 44, 34, 122, 101, 114, 111, 45, 105, 112, 99, 45, 99, 112, 121, 116, 104, 111, 110, 34, 44, 34, 108, 105, 118, 101, 45, 119, 111, 110, 99, 45, 113, 117, 101, 114, 121, 34, 44, 34, 110, 97, 116, 105, 118, 101, 45, 119, 111, 110, 45, 99, 108, 105, 34, 93, 0
L_str_267:
    .byte 119, 111, 110, 32, 97, 100, 100, 32, 101, 114, 114, 111, 114, 58, 32, 109, 105, 115, 115, 105, 110, 103, 32, 112, 97, 99, 107, 97, 103, 101, 32, 110, 97, 109, 101, 0
L_str_268:
    .byte 48, 46, 49, 46, 48, 0
L_str_269:
    .byte 0
L_str_270:
    .byte 110, 111, 110, 101, 0
L_str_271:
    .byte 46, 0
L_str_272:
    .byte 0
L_str_273:
    .byte 45, 45, 118, 101, 114, 115, 105, 111, 110, 61, 0
L_str_274:
    .byte 45, 45, 112, 97, 116, 104, 61, 0
L_str_275:
    .byte 45, 45, 99, 97, 112, 115, 61, 0
L_str_276:
    .byte 45, 45, 100, 105, 114, 61, 0
L_str_277:
    .byte 45, 45, 114, 101, 103, 105, 115, 116, 114, 121, 61, 0
L_str_278:
    .byte 119, 111, 110, 32, 97, 100, 100, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 112, 97, 99, 107, 97, 103, 101, 32, 110, 97, 109, 101, 32, 39, 0
L_str_279:
    .byte 39, 0
L_str_280:
    .byte 47, 105, 110, 100, 101, 120, 47, 0
L_str_281:
    .byte 46, 106, 115, 111, 110, 0
L_str_282:
    .byte 119, 111, 110, 32, 97, 100, 100, 32, 101, 114, 114, 111, 114, 58, 32, 112, 97, 99, 107, 97, 103, 101, 32, 39, 0
L_str_283:
    .byte 39, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 32, 105, 110, 32, 114, 101, 103, 105, 115, 116, 114, 121, 32, 0
L_str_284:
    .byte 118, 101, 114, 115, 0
L_str_285:
    .byte 94, 0
L_str_286:
    .byte 119, 111, 110, 32, 97, 100, 100, 32, 101, 114, 114, 111, 114, 58, 32, 114, 101, 103, 105, 115, 116, 114, 121, 32, 118, 101, 114, 115, 105, 111, 110, 32, 0
L_str_287:
    .byte 32, 100, 111, 101, 115, 32, 110, 111, 116, 32, 115, 97, 116, 105, 115, 102, 121, 32, 0
L_str_288:
    .byte 47, 119, 111, 110, 46, 116, 111, 109, 108, 0
L_str_289:
    .byte 47, 119, 111, 110, 46, 108, 111, 99, 107, 0
L_str_290:
    .byte 119, 111, 110, 32, 97, 100, 100, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 99, 104, 97, 114, 97, 99, 116, 101, 114, 115, 32, 105, 110, 32, 112, 97, 99, 107, 97, 103, 101, 32, 109, 101, 116, 97, 100, 97, 116, 97, 32, 40, 113, 117, 111, 116, 101, 115, 47, 110, 101, 119, 108, 105, 110, 101, 115, 47, 98, 114, 97, 99, 107, 101, 116, 115, 32, 102, 111, 114, 98, 105, 100, 100, 101, 110, 41, 0
L_str_291:
    .byte 91, 112, 97, 99, 107, 97, 103, 101, 93, 10, 110, 97, 109, 101, 32, 61, 32, 34, 119, 111, 110, 45, 97, 112, 112, 34, 10, 118, 101, 114, 115, 105, 111, 110, 32, 61, 32, 34, 48, 46, 49, 46, 48, 34, 10, 101, 100, 105, 116, 105, 111, 110, 32, 61, 32, 34, 50, 48, 50, 54, 34, 10, 10, 91, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 93, 10, 97, 108, 108, 111, 119, 32, 61, 32, 91, 34, 105, 111, 34, 44, 32, 34, 102, 102, 105, 34, 93, 10, 0
L_str_292:
    .byte 91, 100, 101, 112, 101, 110, 100, 101, 110, 99, 105, 101, 115, 93, 0
L_str_293:
    .byte 10, 91, 100, 101, 112, 101, 110, 100, 101, 110, 99, 105, 101, 115, 93, 10, 0
L_str_294:
    .byte 32, 61, 32, 0
L_str_295:
    .byte 32, 118, 101, 114, 115, 105, 111, 110, 32, 61, 32, 34, 0
L_str_296:
    .byte 34, 0
L_str_297:
    .byte 44, 32, 112, 97, 116, 104, 32, 61, 32, 34, 0
L_str_298:
    .byte 34, 0
L_str_299:
    .byte 44, 32, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 32, 61, 32, 34, 0
L_str_300:
    .byte 34, 32, 0
L_str_301:
    .byte 10, 0
L_str_302:
    .byte 64, 0
L_str_303:
    .byte 124, 0
L_str_304:
    .byte 124, 0
L_str_305:
    .byte 35, 32, 87, 79, 78, 32, 100, 101, 116, 101, 114, 109, 105, 110, 105, 115, 116, 105, 99, 32, 108, 111, 99, 107, 102, 105, 108, 101, 32, 118, 50, 10, 108, 111, 99, 107, 95, 118, 101, 114, 115, 105, 111, 110, 32, 61, 32, 50, 10, 0
L_str_306:
    .byte 10, 91, 91, 112, 97, 99, 107, 97, 103, 101, 93, 93, 10, 110, 97, 109, 101, 32, 61, 32, 34, 0
L_str_307:
    .byte 34, 10, 118, 101, 114, 115, 105, 111, 110, 32, 61, 32, 34, 0
L_str_308:
    .byte 34, 10, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 32, 61, 32, 34, 0
L_str_309:
    .byte 34, 10, 105, 110, 116, 101, 103, 114, 105, 116, 121, 95, 115, 104, 97, 50, 53, 54, 32, 61, 32, 34, 0
L_str_310:
    .byte 34, 10, 105, 110, 116, 101, 103, 114, 105, 116, 121, 95, 102, 110, 118, 54, 52, 32, 61, 32, 34, 0
L_str_311:
    .byte 34, 10, 0
L_str_312:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_313:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 97, 100, 100, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 112, 97, 99, 107, 97, 103, 101, 34, 58, 34, 0
L_str_314:
    .byte 34, 44, 34, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 0
L_str_315:
    .byte 34, 44, 34, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 34, 58, 34, 0
L_str_316:
    .byte 34, 44, 34, 108, 111, 99, 107, 102, 105, 108, 101, 34, 58, 34, 0
L_str_317:
    .byte 34, 0
L_str_318:
    .byte 119, 111, 110, 32, 97, 100, 100, 58, 32, 97, 100, 100, 101, 100, 32, 0
L_str_319:
    .byte 64, 0
L_str_320:
    .byte 32, 40, 99, 97, 112, 115, 61, 0
L_str_321:
    .byte 41, 32, 45, 62, 32, 119, 111, 110, 46, 108, 111, 99, 107, 0
L_str_322:
    .byte 46, 0
L_str_323:
    .byte 46, 47, 114, 101, 103, 105, 115, 116, 114, 121, 0
L_str_324:
    .byte 45, 45, 100, 105, 114, 61, 0
L_str_325:
    .byte 45, 45, 114, 101, 103, 105, 115, 116, 114, 121, 61, 0
L_str_326:
    .byte 47, 119, 111, 110, 46, 116, 111, 109, 108, 0
L_str_327:
    .byte 119, 111, 110, 32, 112, 117, 98, 108, 105, 115, 104, 32, 101, 114, 114, 111, 114, 58, 32, 119, 111, 110, 46, 116, 111, 109, 108, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 0
L_str_328:
    .byte 110, 97, 109, 101, 0
L_str_329:
    .byte 118, 101, 114, 115, 105, 111, 110, 0
L_str_330:
    .byte 119, 111, 110, 32, 112, 117, 98, 108, 105, 115, 104, 32, 101, 114, 114, 111, 114, 58, 32, 109, 105, 115, 115, 105, 110, 103, 32, 112, 97, 99, 107, 97, 103, 101, 32, 110, 97, 109, 101, 32, 105, 110, 32, 119, 111, 110, 46, 116, 111, 109, 108, 0
L_str_331:
    .byte 48, 46, 49, 46, 48, 0
L_str_332:
    .byte 119, 111, 110, 32, 112, 117, 98, 108, 105, 115, 104, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 99, 104, 97, 114, 97, 99, 116, 101, 114, 115, 32, 105, 110, 32, 112, 97, 99, 107, 97, 103, 101, 32, 109, 101, 116, 97, 100, 97, 116, 97, 0
L_str_333:
    .byte 47, 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_334:
    .byte 47, 105, 110, 100, 101, 120, 0
L_str_335:
    .byte 47, 0
L_str_336:
    .byte 46, 106, 115, 111, 110, 0
L_str_337:
    .byte 34, 110, 97, 109, 101, 34, 58, 34, 0
L_str_338:
    .byte 34, 44, 34, 118, 101, 114, 115, 34, 58, 34, 0
L_str_339:
    .byte 34, 44, 34, 101, 100, 105, 116, 105, 111, 110, 34, 58, 34, 50, 48, 50, 54, 34, 44, 34, 99, 107, 115, 117, 109, 34, 58, 34, 0
L_str_340:
    .byte 34, 44, 34, 121, 97, 110, 107, 101, 100, 34, 58, 102, 97, 108, 115, 101, 0
L_str_341:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_342:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 112, 117, 98, 108, 105, 115, 104, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 112, 97, 99, 107, 97, 103, 101, 34, 58, 34, 0
L_str_343:
    .byte 34, 44, 34, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 0
L_str_344:
    .byte 34, 44, 34, 99, 107, 115, 117, 109, 34, 58, 34, 0
L_str_345:
    .byte 34, 0
L_str_346:
    .byte 119, 111, 110, 32, 112, 117, 98, 108, 105, 115, 104, 58, 32, 112, 117, 98, 108, 105, 115, 104, 101, 100, 32, 0
L_str_347:
    .byte 64, 0
L_str_348:
    .byte 32, 40, 115, 104, 97, 50, 53, 54, 61, 0
L_str_349:
    .byte 41, 32, 45, 62, 32, 0
L_str_350:
    .byte 46, 0
L_str_351:
    .byte 45, 45, 0
L_str_352:
    .byte 47, 119, 111, 110, 46, 108, 111, 99, 107, 0
L_str_353:
    .byte 119, 111, 110, 32, 117, 112, 100, 97, 116, 101, 58, 32, 110, 111, 32, 119, 111, 110, 46, 108, 111, 99, 107, 32, 102, 111, 117, 110, 100, 32, 40, 110, 111, 116, 104, 105, 110, 103, 32, 116, 111, 32, 117, 112, 100, 97, 116, 101, 41, 0
L_str_354:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_355:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 117, 112, 100, 97, 116, 101, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 108, 111, 99, 107, 102, 105, 108, 101, 95, 115, 104, 97, 50, 53, 54, 34, 58, 34, 0
L_str_356:
    .byte 34, 0
L_str_357:
    .byte 119, 111, 110, 32, 117, 112, 100, 97, 116, 101, 58, 32, 118, 101, 114, 105, 102, 105, 101, 100, 32, 0
L_str_358:
    .byte 32, 40, 115, 104, 97, 50, 53, 54, 61, 0
L_str_359:
    .byte 41, 0
L_str_360:
    .byte 46, 0
L_str_361:
    .byte 45, 45, 0
L_str_362:
    .byte 47, 119, 111, 110, 46, 116, 111, 109, 108, 0
L_str_363:
    .byte 47, 119, 111, 110, 46, 108, 111, 99, 107, 0
L_str_364:
    .byte 119, 111, 110, 32, 97, 117, 100, 105, 116, 45, 99, 97, 112, 115, 32, 101, 114, 114, 111, 114, 58, 32, 119, 111, 110, 46, 116, 111, 109, 108, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 0
L_str_365:
    .byte 91, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 93, 0
L_str_366:
    .byte 97, 108, 108, 111, 119, 0
L_str_367:
    .byte 110, 101, 116, 0
L_str_368:
    .byte 101, 120, 101, 99, 0
L_str_369:
    .byte 102, 115, 95, 119, 114, 105, 116, 101, 0
L_str_370:
    .byte 91, 91, 112, 97, 99, 107, 97, 103, 101, 93, 93, 0
L_str_371:
    .byte 64, 0
L_str_372:
    .byte 124, 0
L_str_373:
    .byte 110, 101, 116, 0
L_str_374:
    .byte 101, 120, 101, 99, 0
L_str_375:
    .byte 102, 115, 95, 119, 114, 105, 116, 101, 0
L_str_376:
    .byte 110, 97, 109, 101, 32, 61, 32, 34, 0
L_str_377:
    .byte 110, 97, 109, 101, 0
L_str_378:
    .byte 118, 101, 114, 115, 105, 111, 110, 32, 61, 32, 34, 0
L_str_379:
    .byte 118, 101, 114, 115, 105, 111, 110, 0
L_str_380:
    .byte 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 32, 61, 32, 34, 0
L_str_381:
    .byte 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 0
L_str_382:
    .byte 105, 110, 116, 101, 103, 114, 105, 116, 121, 95, 115, 104, 97, 50, 53, 54, 32, 61, 32, 34, 0
L_str_383:
    .byte 105, 110, 116, 101, 103, 114, 105, 116, 121, 95, 115, 104, 97, 50, 53, 54, 0
L_str_384:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_385:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 97, 117, 100, 105, 116, 45, 99, 97, 112, 115, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 0
L_str_386:
    .byte 111, 107, 0
L_str_387:
    .byte 118, 105, 111, 108, 97, 116, 105, 111, 110, 0
L_str_388:
    .byte 34, 44, 34, 108, 111, 99, 107, 102, 105, 108, 101, 95, 112, 114, 101, 115, 101, 110, 116, 34, 58, 0
L_str_389:
    .byte 44, 34, 105, 110, 116, 101, 103, 114, 105, 116, 121, 95, 111, 107, 34, 58, 0
L_str_390:
    .byte 44, 34, 99, 111, 109, 112, 108, 105, 97, 110, 116, 34, 58, 0
L_str_391:
    .byte 119, 111, 110, 32, 97, 117, 100, 105, 116, 45, 99, 97, 112, 115, 58, 32, 108, 111, 99, 107, 102, 105, 108, 101, 61, 0
L_str_392:
    .byte 32, 105, 110, 116, 101, 103, 114, 105, 116, 121, 61, 0
L_str_393:
    .byte 32, 99, 111, 109, 112, 108, 105, 97, 110, 116, 61, 0
L_str_394:
    .byte 45, 45, 0
L_str_395:
    .byte 119, 111, 110, 32, 97, 117, 100, 105, 116, 45, 100, 101, 112, 115, 32, 101, 114, 114, 111, 114, 58, 32, 98, 105, 110, 97, 114, 121, 32, 112, 97, 116, 104, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 32, 111, 114, 32, 105, 110, 118, 97, 108, 105, 100, 0
L_str_396:
    .byte 108, 100, 100, 0
L_str_397:
    .byte 45, 45, 0
L_str_398:
    .byte 108, 100, 100, 0
L_str_399:
    .byte 111, 116, 111, 111, 108, 0
L_str_400:
    .byte 45, 76, 0
L_str_401:
    .byte 111, 116, 111, 111, 108, 0
L_str_402:
    .byte 110, 111, 116, 32, 97, 32, 100, 121, 110, 97, 109, 105, 99, 32, 101, 120, 101, 99, 117, 116, 97, 98, 108, 101, 0
L_str_403:
    .byte 115, 116, 97, 116, 105, 99, 97, 108, 108, 121, 32, 108, 105, 110, 107, 101, 100, 0
L_str_404:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_405:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 97, 117, 100, 105, 116, 45, 100, 101, 112, 115, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 98, 105, 110, 97, 114, 121, 34, 58, 34, 0
L_str_406:
    .byte 34, 44, 34, 98, 105, 110, 97, 114, 121, 95, 98, 121, 116, 101, 115, 34, 58, 0
L_str_407:
    .byte 44, 34, 105, 110, 115, 112, 101, 99, 116, 111, 114, 34, 58, 34, 0
L_str_408:
    .byte 34, 44, 34, 115, 116, 97, 116, 105, 99, 95, 98, 105, 110, 97, 114, 121, 34, 58, 0
L_str_409:
    .byte 44, 34, 100, 101, 112, 95, 108, 105, 110, 101, 115, 34, 58, 0
L_str_410:
    .byte 119, 111, 110, 32, 97, 117, 100, 105, 116, 45, 100, 101, 112, 115, 58, 32, 98, 105, 110, 97, 114, 121, 61, 0
L_str_411:
    .byte 32, 98, 121, 116, 101, 115, 61, 0
L_str_412:
    .byte 32, 105, 110, 115, 112, 101, 99, 116, 111, 114, 61, 0
L_str_413:
    .byte 32, 115, 116, 97, 116, 105, 99, 61, 0
L_str_414:
    .byte 32, 100, 101, 112, 95, 108, 105, 110, 101, 115, 61, 0
L_str_415:
    .byte 115, 114, 99, 47, 109, 97, 105, 110, 46, 119, 111, 110, 0
L_str_416:
    .byte 45, 45, 0
L_str_417:
    .byte 119, 111, 110, 32, 112, 114, 111, 102, 105, 108, 101, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 116, 97, 114, 103, 101, 116, 32, 112, 97, 116, 104, 0
L_str_418:
    .byte 119, 111, 110, 95, 112, 114, 111, 102, 95, 0
L_str_419:
    .byte 98, 117, 105, 108, 100, 0
L_str_420:
    .byte 45, 45, 114, 101, 108, 101, 97, 115, 101, 0
L_str_421:
    .byte 45, 111, 0
L_str_422:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_423:
    .byte 34, 115, 99, 104, 101, 109, 97, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 119, 111, 110, 46, 99, 108, 105, 47, 118, 49, 34, 44, 34, 99, 111, 109, 109, 97, 110, 100, 34, 58, 34, 112, 114, 111, 102, 105, 108, 101, 34, 44, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 111, 107, 34, 44, 34, 99, 111, 109, 112, 105, 108, 101, 95, 109, 115, 34, 58, 0
L_str_424:
    .byte 44, 34, 114, 117, 110, 95, 117, 115, 34, 58, 0
L_str_425:
    .byte 44, 34, 98, 105, 110, 97, 114, 121, 95, 98, 121, 116, 101, 115, 34, 58, 0
L_str_426:
    .byte 44, 34, 101, 120, 105, 116, 95, 99, 111, 100, 101, 34, 58, 0
L_str_427:
    .byte 119, 111, 110, 32, 112, 114, 111, 102, 105, 108, 101, 58, 32, 99, 111, 109, 112, 105, 108, 101, 95, 109, 115, 61, 0
L_str_428:
    .byte 32, 114, 117, 110, 95, 117, 115, 61, 0
L_str_429:
    .byte 32, 98, 105, 110, 97, 114, 121, 95, 98, 121, 116, 101, 115, 61, 0
L_str_430:
    .byte 32, 101, 120, 105, 116, 61, 0
L_str_431:
    .byte 105, 100, 0
L_str_432:
    .byte 109, 101, 116, 104, 111, 100, 0
L_str_433:
    .byte 119, 111, 110, 47, 115, 104, 117, 116, 100, 111, 119, 110, 0
L_str_434:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_435:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 123, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 115, 104, 117, 116, 100, 111, 119, 110, 34, 125, 0
L_str_436:
    .byte 119, 111, 110, 47, 118, 101, 114, 115, 105, 111, 110, 0
L_str_437:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_438:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 123, 34, 119, 111, 110, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 34, 44, 34, 99, 111, 109, 112, 105, 108, 101, 114, 95, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 34, 44, 34, 112, 121, 116, 104, 111, 110, 95, 100, 101, 112, 101, 110, 100, 101, 110, 99, 121, 34, 58, 102, 97, 108, 115, 101, 125, 0
L_str_439:
    .byte 119, 111, 110, 47, 101, 120, 112, 108, 97, 105, 110, 0
L_str_440:
    .byte 99, 111, 100, 101, 0
L_str_441:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_442:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 0
L_str_443:
    .byte 34, 99, 111, 100, 101, 34, 58, 34, 0
L_str_444:
    .byte 34, 44, 34, 116, 105, 116, 108, 101, 34, 58, 34, 0
L_str_445:
    .byte 34, 0
L_str_446:
    .byte 119, 111, 110, 47, 113, 117, 101, 114, 121, 0
L_str_447:
    .byte 102, 105, 108, 101, 0
L_str_448:
    .byte 107, 105, 110, 100, 0
L_str_449:
    .byte 110, 97, 109, 101, 0
L_str_450:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_451:
    .byte 44, 34, 101, 114, 114, 111, 114, 34, 58, 123, 34, 99, 111, 100, 101, 34, 58, 45, 51, 50, 54, 48, 50, 44, 34, 109, 101, 115, 115, 97, 103, 101, 34, 58, 34, 105, 110, 118, 97, 108, 105, 100, 32, 112, 97, 114, 97, 109, 115, 34, 125, 0
L_str_452:
    .byte 113, 117, 101, 114, 121, 0
L_str_453:
    .byte 45, 45, 107, 105, 110, 100, 61, 0
L_str_454:
    .byte 45, 45, 110, 97, 109, 101, 61, 0
L_str_455:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_456:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 0
L_str_457:
    .byte 123, 34, 115, 116, 97, 116, 117, 115, 34, 58, 34, 101, 114, 114, 111, 114, 34, 125, 0
L_str_458:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_459:
    .byte 44, 34, 101, 114, 114, 111, 114, 34, 58, 123, 34, 99, 111, 100, 101, 34, 58, 45, 51, 50, 54, 48, 49, 44, 34, 109, 101, 115, 115, 97, 103, 101, 34, 58, 34, 109, 101, 116, 104, 111, 100, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 34, 125, 0
L_str_460:
    .byte 67, 111, 110, 116, 101, 110, 116, 45, 76, 101, 110, 103, 116, 104, 58, 32, 0
L_str_461:
    .byte 13, 10, 13, 10, 0
L_str_462:
    .byte 102, 105, 108, 101, 58, 47, 47, 0
L_str_463:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 109, 101, 116, 104, 111, 100, 34, 58, 34, 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 112, 117, 98, 108, 105, 115, 104, 68, 105, 97, 103, 110, 111, 115, 116, 105, 99, 115, 34, 44, 34, 112, 97, 114, 97, 109, 115, 34, 58, 0
L_str_464:
    .byte 34, 117, 114, 105, 34, 58, 34, 0
L_str_465:
    .byte 34, 44, 34, 100, 105, 97, 103, 110, 111, 115, 116, 105, 99, 115, 34, 58, 91, 0
L_str_466:
    .byte 99, 104, 101, 99, 107, 0
L_str_467:
    .byte 45, 45, 102, 111, 114, 109, 97, 116, 61, 106, 115, 111, 110, 0
L_str_468:
    .byte 115, 116, 97, 116, 117, 115, 0
L_str_469:
    .byte 111, 107, 0
L_str_470:
    .byte 102, 105, 114, 115, 116, 95, 108, 105, 110, 101, 0
L_str_471:
    .byte 102, 105, 114, 115, 116, 95, 99, 111, 108, 0
L_str_472:
    .byte 102, 105, 114, 115, 116, 95, 99, 111, 100, 101, 0
L_str_473:
    .byte 34, 114, 97, 110, 103, 101, 34, 58, 0
L_str_474:
    .byte 34, 115, 116, 97, 114, 116, 34, 58, 0
L_str_475:
    .byte 34, 108, 105, 110, 101, 34, 58, 0
L_str_476:
    .byte 44, 34, 99, 104, 97, 114, 97, 99, 116, 101, 114, 34, 58, 0
L_str_477:
    .byte 44, 34, 101, 110, 100, 34, 58, 0
L_str_478:
    .byte 34, 108, 105, 110, 101, 34, 58, 0
L_str_479:
    .byte 44, 34, 99, 104, 97, 114, 97, 99, 116, 101, 114, 34, 58, 0
L_str_480:
    .byte 44, 34, 115, 101, 118, 101, 114, 105, 116, 121, 34, 58, 49, 44, 34, 115, 111, 117, 114, 99, 101, 34, 58, 34, 119, 111, 110, 99, 34, 44, 34, 99, 111, 100, 101, 34, 58, 34, 0
L_str_481:
    .byte 34, 44, 34, 109, 101, 115, 115, 97, 103, 101, 34, 58, 34, 87, 79, 78, 32, 100, 105, 97, 103, 110, 111, 115, 116, 105, 99, 32, 0
L_str_482:
    .byte 34, 0
L_str_483:
    .byte 93, 0
L_str_484:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_485:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 91, 0
L_str_486:
    .byte 102, 110, 32, 0
L_str_487:
    .byte 112, 117, 98, 32, 102, 110, 32, 0
L_str_488:
    .byte 115, 116, 114, 117, 99, 116, 32, 0
L_str_489:
    .byte 112, 117, 98, 32, 115, 116, 114, 117, 99, 116, 32, 0
L_str_490:
    .byte 101, 110, 117, 109, 32, 0
L_str_491:
    .byte 112, 117, 98, 32, 101, 110, 117, 109, 32, 0
L_str_492:
    .byte 116, 114, 97, 105, 116, 32, 0
L_str_493:
    .byte 112, 117, 98, 32, 116, 114, 97, 105, 116, 32, 0
L_str_494:
    .byte 44, 0
L_str_495:
    .byte 34, 110, 97, 109, 101, 34, 58, 34, 0
L_str_496:
    .byte 34, 44, 34, 107, 105, 110, 100, 34, 58, 0
L_str_497:
    .byte 44, 34, 108, 111, 99, 97, 116, 105, 111, 110, 34, 58, 0
L_str_498:
    .byte 34, 117, 114, 105, 34, 58, 34, 0
L_str_499:
    .byte 34, 44, 34, 114, 97, 110, 103, 101, 34, 58, 0
L_str_500:
    .byte 34, 115, 116, 97, 114, 116, 34, 58, 0
L_str_501:
    .byte 34, 108, 105, 110, 101, 34, 58, 0
L_str_502:
    .byte 44, 34, 99, 104, 97, 114, 97, 99, 116, 101, 114, 34, 58, 48, 0
L_str_503:
    .byte 44, 34, 101, 110, 100, 34, 58, 0
L_str_504:
    .byte 34, 108, 105, 110, 101, 34, 58, 0
L_str_505:
    .byte 44, 34, 99, 104, 97, 114, 97, 99, 116, 101, 114, 34, 58, 0
L_str_506:
    .byte 93, 0
L_str_507:
    .byte 112, 117, 98, 32, 102, 110, 32, 0
L_str_508:
    .byte 102, 110, 32, 0
L_str_509:
    .byte 112, 117, 98, 32, 115, 116, 114, 117, 99, 116, 32, 0
L_str_510:
    .byte 115, 116, 114, 117, 99, 116, 32, 0
L_str_511:
    .byte 112, 117, 98, 32, 101, 110, 117, 109, 32, 0
L_str_512:
    .byte 101, 110, 117, 109, 32, 0
L_str_513:
    .byte 112, 117, 98, 32, 116, 114, 97, 105, 116, 32, 0
L_str_514:
    .byte 116, 114, 97, 105, 116, 32, 0
L_str_515:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_516:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 0
L_str_517:
    .byte 34, 99, 111, 110, 116, 101, 110, 116, 115, 34, 58, 0
L_str_518:
    .byte 34, 107, 105, 110, 100, 34, 58, 34, 109, 97, 114, 107, 100, 111, 119, 110, 34, 44, 34, 118, 97, 108, 117, 101, 34, 58, 34, 96, 96, 96, 119, 111, 110, 92, 110, 0
L_str_519:
    .byte 92, 110, 96, 96, 96, 34, 0
L_str_520:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 110, 117, 108, 108, 0
L_str_521:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_522:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 0
L_str_523:
    .byte 34, 117, 114, 105, 34, 58, 34, 0
L_str_524:
    .byte 34, 44, 34, 114, 97, 110, 103, 101, 34, 58, 0
L_str_525:
    .byte 34, 115, 116, 97, 114, 116, 34, 58, 0
L_str_526:
    .byte 34, 108, 105, 110, 101, 34, 58, 0
L_str_527:
    .byte 44, 34, 99, 104, 97, 114, 97, 99, 116, 101, 114, 34, 58, 48, 0
L_str_528:
    .byte 44, 34, 101, 110, 100, 34, 58, 0
L_str_529:
    .byte 34, 108, 105, 110, 101, 34, 58, 0
L_str_530:
    .byte 44, 34, 99, 104, 97, 114, 97, 99, 116, 101, 114, 34, 58, 49, 0
L_str_531:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 110, 117, 108, 108, 0
L_str_532:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_533:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 91, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 102, 110, 34, 44, 34, 107, 105, 110, 100, 34, 58, 49, 52, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 102, 117, 110, 99, 116, 105, 111, 110, 32, 100, 101, 99, 108, 97, 114, 97, 116, 105, 111, 110, 34, 125, 44, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 115, 116, 114, 117, 99, 116, 34, 44, 34, 107, 105, 110, 100, 34, 58, 49, 52, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 115, 116, 114, 117, 99, 116, 32, 116, 121, 112, 101, 34, 125, 44, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 101, 110, 117, 109, 34, 44, 34, 107, 105, 110, 100, 34, 58, 49, 52, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 116, 97, 103, 103, 101, 100, 32, 101, 110, 117, 109, 32, 47, 32, 65, 68, 84, 34, 125, 44, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 109, 97, 116, 99, 104, 34, 44, 34, 107, 105, 110, 100, 34, 58, 49, 52, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 101, 120, 104, 97, 117, 115, 116, 105, 118, 101, 32, 112, 97, 116, 116, 101, 114, 110, 32, 109, 97, 116, 99, 104, 34, 125, 44, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 115, 116, 100, 58, 58, 99, 111, 108, 108, 101, 99, 116, 105, 111, 110, 115, 58, 58, 118, 101, 99, 34, 44, 34, 107, 105, 110, 100, 34, 58, 57, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 86, 101, 99, 32, 47, 32, 73, 54, 52, 66, 117, 102, 32, 47, 32, 66, 121, 116, 101, 66, 117, 102, 34, 125, 44, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 115, 116, 100, 58, 58, 109, 97, 116, 104, 58, 58, 116, 101, 110, 115, 111, 114, 34, 44, 34, 107, 105, 110, 100, 34, 58, 57, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 83, 73, 77, 68, 32, 116, 101, 110, 115, 111, 114, 32, 112, 114, 105, 109, 105, 116, 105, 118, 101, 115, 34, 125, 44, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 115, 116, 100, 58, 58, 109, 101, 109, 58, 58, 97, 114, 101, 110, 97, 34, 44, 34, 107, 105, 110, 100, 34, 58, 57, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 79, 40, 49, 41, 32, 98, 117, 109, 112, 32, 65, 114, 101, 110, 97, 32, 97, 108, 108, 111, 99, 97, 116, 111, 114, 34, 125, 44, 123, 34, 108, 97, 98, 101, 108, 34, 58, 34, 115, 116, 100, 58, 58, 115, 121, 110, 99, 58, 58, 115, 99, 111, 112, 101, 34, 44, 34, 107, 105, 110, 100, 34, 58, 57, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 90, 101, 114, 111, 45, 71, 73, 76, 32, 115, 116, 114, 117, 99, 116, 117, 114, 101, 100, 32, 99, 111, 110, 99, 117, 114, 114, 101, 110, 99, 121, 34, 125, 0
L_str_534:
    .byte 34, 108, 97, 98, 101, 108, 34, 58, 34, 0
L_str_535:
    .byte 34, 44, 34, 107, 105, 110, 100, 34, 58, 51, 44, 34, 100, 101, 116, 97, 105, 108, 34, 58, 34, 0
L_str_536:
    .byte 34, 0
L_str_537:
    .byte 93, 0
L_str_538:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_539:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 91, 123, 34, 116, 105, 116, 108, 101, 34, 58, 34, 87, 79, 78, 58, 32, 82, 117, 110, 32, 96, 119, 111, 110, 32, 102, 105, 120, 96, 32, 97, 117, 116, 111, 45, 114, 101, 112, 97, 105, 114, 34, 44, 34, 107, 105, 110, 100, 34, 58, 34, 113, 117, 105, 99, 107, 102, 105, 120, 34, 125, 93, 0
L_str_540:
    .byte 67, 111, 110, 116, 101, 110, 116, 45, 76, 101, 110, 103, 116, 104, 58, 0
L_str_541:
    .byte 109, 101, 116, 104, 111, 100, 0
L_str_542:
    .byte 105, 100, 0
L_str_543:
    .byte 105, 110, 105, 116, 105, 97, 108, 105, 122, 101, 0
L_str_544:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_545:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 123, 34, 99, 97, 112, 97, 98, 105, 108, 105, 116, 105, 101, 115, 34, 58, 123, 34, 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 83, 121, 110, 99, 34, 58, 49, 44, 34, 100, 111, 99, 117, 109, 101, 110, 116, 83, 121, 109, 98, 111, 108, 80, 114, 111, 118, 105, 100, 101, 114, 34, 58, 116, 114, 117, 101, 44, 34, 104, 111, 118, 101, 114, 80, 114, 111, 118, 105, 100, 101, 114, 34, 58, 116, 114, 117, 101, 44, 34, 100, 101, 102, 105, 110, 105, 116, 105, 111, 110, 80, 114, 111, 118, 105, 100, 101, 114, 34, 58, 116, 114, 117, 101, 44, 34, 99, 111, 109, 112, 108, 101, 116, 105, 111, 110, 80, 114, 111, 118, 105, 100, 101, 114, 34, 58, 123, 34, 116, 114, 105, 103, 103, 101, 114, 67, 104, 97, 114, 97, 99, 116, 101, 114, 115, 34, 58, 91, 34, 46, 34, 44, 34, 58, 34, 93, 125, 44, 34, 99, 111, 100, 101, 65, 99, 116, 105, 111, 110, 80, 114, 111, 118, 105, 100, 101, 114, 34, 58, 116, 114, 117, 101, 125, 44, 34, 115, 101, 114, 118, 101, 114, 73, 110, 102, 111, 34, 58, 123, 34, 110, 97, 109, 101, 34, 58, 34, 119, 111, 110, 45, 108, 115, 112, 45, 110, 97, 116, 105, 118, 101, 34, 44, 34, 118, 101, 114, 115, 105, 111, 110, 34, 58, 34, 52, 46, 48, 46, 49, 45, 97, 101, 116, 104, 101, 114, 34, 125, 125, 0
L_str_546:
    .byte 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 100, 105, 100, 79, 112, 101, 110, 0
L_str_547:
    .byte 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 100, 105, 100, 67, 104, 97, 110, 103, 101, 0
L_str_548:
    .byte 117, 114, 105, 0
L_str_549:
    .byte 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 100, 111, 99, 117, 109, 101, 110, 116, 83, 121, 109, 98, 111, 108, 0
L_str_550:
    .byte 117, 114, 105, 0
L_str_551:
    .byte 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 104, 111, 118, 101, 114, 0
L_str_552:
    .byte 117, 114, 105, 0
L_str_553:
    .byte 108, 105, 110, 101, 0
L_str_554:
    .byte 99, 104, 97, 114, 97, 99, 116, 101, 114, 0
L_str_555:
    .byte 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 100, 101, 102, 105, 110, 105, 116, 105, 111, 110, 0
L_str_556:
    .byte 117, 114, 105, 0
L_str_557:
    .byte 108, 105, 110, 101, 0
L_str_558:
    .byte 99, 104, 97, 114, 97, 99, 116, 101, 114, 0
L_str_559:
    .byte 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 99, 111, 109, 112, 108, 101, 116, 105, 111, 110, 0
L_str_560:
    .byte 117, 114, 105, 0
L_str_561:
    .byte 116, 101, 120, 116, 68, 111, 99, 117, 109, 101, 110, 116, 47, 99, 111, 100, 101, 65, 99, 116, 105, 111, 110, 0
L_str_562:
    .byte 115, 104, 117, 116, 100, 111, 119, 110, 0
L_str_563:
    .byte 34, 106, 115, 111, 110, 114, 112, 99, 34, 58, 34, 50, 46, 48, 34, 44, 34, 105, 100, 34, 58, 0
L_str_564:
    .byte 44, 34, 114, 101, 115, 117, 108, 116, 34, 58, 110, 117, 108, 108, 0
L_str_565:
    .byte 101, 120, 105, 116, 0
L_str_566:
    .byte 85, 115, 97, 103, 101, 58, 32, 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 60, 114, 117, 115, 116, 124, 112, 121, 124, 99, 112, 112, 62, 32, 60, 110, 97, 109, 101, 95, 111, 114, 95, 104, 101, 97, 100, 101, 114, 62, 32, 91, 118, 101, 114, 115, 105, 111, 110, 93, 0
L_str_567:
    .byte 114, 117, 115, 116, 0
L_str_568:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 99, 114, 97, 116, 101, 32, 110, 97, 109, 101, 32, 39, 0
L_str_569:
    .byte 39, 0
L_str_570:
    .byte 42, 0
L_str_571:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 99, 114, 97, 116, 101, 32, 118, 101, 114, 115, 105, 111, 110, 32, 39, 0
L_str_572:
    .byte 39, 0
L_str_573:
    .byte 98, 114, 105, 100, 103, 101, 95, 114, 117, 115, 116, 95, 0
L_str_574:
    .byte 47, 115, 114, 99, 0
L_str_575:
    .byte 47, 67, 97, 114, 103, 111, 46, 116, 111, 109, 108, 0
L_str_576:
    .byte 91, 112, 97, 99, 107, 97, 103, 101, 93, 10, 110, 97, 109, 101, 32, 61, 32, 34, 119, 111, 110, 95, 98, 114, 105, 100, 103, 101, 95, 0
L_str_577:
    .byte 34, 10, 118, 101, 114, 115, 105, 111, 110, 32, 61, 32, 34, 48, 46, 49, 46, 48, 34, 10, 101, 100, 105, 116, 105, 111, 110, 32, 61, 32, 34, 50, 48, 50, 49, 34, 10, 10, 91, 108, 105, 98, 93, 10, 99, 114, 97, 116, 101, 45, 116, 121, 112, 101, 32, 61, 32, 91, 34, 115, 116, 97, 116, 105, 99, 108, 105, 98, 34, 93, 10, 10, 91, 100, 101, 112, 101, 110, 100, 101, 110, 99, 105, 101, 115, 93, 10, 0
L_str_578:
    .byte 32, 61, 32, 34, 0
L_str_579:
    .byte 34, 10, 0
L_str_580:
    .byte 47, 108, 105, 98, 46, 114, 115, 0
L_str_581:
    .byte 35, 91, 110, 111, 95, 109, 97, 110, 103, 108, 101, 93, 10, 112, 117, 98, 32, 101, 120, 116, 101, 114, 110, 32, 34, 67, 34, 32, 102, 110, 32, 119, 111, 110, 95, 114, 117, 115, 116, 95, 0
L_str_582:
    .byte 95, 114, 101, 97, 100, 121, 40, 41, 32, 45, 62, 32, 105, 54, 52, 32, 123, 10, 32, 32, 32, 32, 49, 10, 125, 10, 0
L_str_583:
    .byte 95, 98, 114, 105, 100, 103, 101, 46, 119, 111, 110, 0
L_str_584:
    .byte 47, 47, 32, 65, 117, 116, 111, 45, 103, 101, 110, 101, 114, 97, 116, 101, 100, 32, 82, 117, 115, 116, 32, 67, 114, 97, 116, 101, 32, 66, 114, 105, 100, 103, 101, 32, 102, 111, 114, 32, 96, 0
L_str_585:
    .byte 96, 10, 101, 120, 116, 101, 114, 110, 32, 34, 67, 34, 58, 10, 32, 32, 32, 32, 102, 110, 32, 119, 111, 110, 95, 114, 117, 115, 116, 95, 0
L_str_586:
    .byte 95, 114, 101, 97, 100, 121, 40, 41, 32, 45, 62, 32, 105, 54, 52, 10, 10, 112, 117, 98, 32, 102, 110, 32, 105, 115, 95, 114, 101, 97, 100, 121, 40, 41, 32, 45, 62, 32, 98, 111, 111, 108, 58, 10, 32, 32, 32, 32, 118, 97, 114, 32, 111, 107, 58, 32, 105, 54, 52, 32, 61, 32, 48, 10, 32, 32, 32, 32, 117, 110, 115, 97, 102, 101, 58, 10, 32, 32, 32, 32, 32, 32, 32, 32, 111, 107, 32, 61, 32, 119, 111, 110, 95, 114, 117, 115, 116, 95, 0
L_str_587:
    .byte 95, 114, 101, 97, 100, 121, 40, 41, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 111, 107, 32, 61, 61, 32, 49, 10, 0
L_str_588:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 114, 117, 115, 116, 58, 32, 103, 101, 110, 101, 114, 97, 116, 101, 100, 32, 0
L_str_589:
    .byte 44, 32, 0
L_str_590:
    .byte 44, 32, 97, 110, 100, 32, 0
L_str_591:
    .byte 112, 121, 0
L_str_592:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 112, 121, 116, 104, 111, 110, 32, 109, 111, 100, 117, 108, 101, 32, 110, 97, 109, 101, 32, 39, 0
L_str_593:
    .byte 39, 0
L_str_594:
    .byte 95, 112, 121, 46, 119, 111, 110, 0
L_str_595:
    .byte 105, 109, 112, 111, 114, 116, 32, 115, 116, 100, 58, 58, 112, 121, 116, 104, 111, 110, 58, 58, 99, 112, 121, 116, 104, 111, 110, 10, 10, 112, 117, 98, 32, 102, 110, 32, 97, 118, 97, 105, 108, 97, 98, 108, 101, 40, 41, 32, 45, 62, 32, 98, 111, 111, 108, 58, 10, 32, 32, 32, 32, 105, 102, 32, 110, 111, 116, 32, 99, 112, 121, 116, 104, 111, 110, 58, 58, 105, 110, 105, 116, 40, 41, 58, 10, 32, 32, 32, 32, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 102, 97, 108, 115, 101, 10, 32, 32, 32, 32, 114, 101, 116, 117, 114, 110, 32, 99, 112, 121, 116, 104, 111, 110, 58, 58, 104, 97, 115, 95, 109, 111, 100, 117, 108, 101, 40, 34, 0
L_str_596:
    .byte 34, 41, 10, 0
L_str_597:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 112, 121, 58, 32, 103, 101, 110, 101, 114, 97, 116, 101, 100, 32, 0
L_str_598:
    .byte 99, 112, 112, 0
L_str_599:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 101, 114, 114, 111, 114, 58, 32, 105, 110, 118, 97, 108, 105, 100, 32, 67, 47, 67, 43, 43, 32, 104, 101, 97, 100, 101, 114, 32, 110, 97, 109, 101, 32, 39, 0
L_str_600:
    .byte 39, 0
L_str_601:
    .byte 99, 112, 112, 95, 98, 114, 105, 100, 103, 101, 46, 119, 111, 110, 0
L_str_602:
    .byte 35, 105, 109, 112, 111, 114, 116, 32, 60, 0
L_str_603:
    .byte 62, 10, 10, 47, 47, 32, 76, 105, 110, 107, 32, 119, 105, 116, 104, 58, 32, 119, 111, 110, 99, 32, 98, 117, 105, 108, 100, 32, 45, 45, 114, 101, 108, 101, 97, 115, 101, 32, 45, 73, 46, 32, 97, 112, 112, 46, 119, 111, 110, 10, 0
L_str_604:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 99, 112, 112, 58, 32, 103, 101, 110, 101, 114, 97, 116, 101, 100, 32, 0
L_str_605:
    .byte 32, 102, 111, 114, 32, 60, 0
L_str_606:
    .byte 62, 0
L_str_607:
    .byte 119, 111, 110, 32, 98, 114, 105, 100, 103, 101, 32, 101, 114, 114, 111, 114, 58, 32, 101, 120, 112, 101, 99, 116, 101, 100, 32, 60, 114, 117, 115, 116, 124, 112, 121, 124, 99, 112, 112, 62, 0
L_str_608:
    .byte 118, 101, 114, 115, 105, 111, 110, 0
L_str_609:
    .byte 45, 45, 118, 101, 114, 115, 105, 111, 110, 0
L_str_610:
    .byte 100, 111, 99, 116, 111, 114, 0
L_str_611:
    .byte 110, 101, 119, 0
L_str_612:
    .byte 99, 104, 101, 99, 107, 0
L_str_613:
    .byte 99, 104, 101, 99, 107, 0
L_str_614:
    .byte 98, 117, 105, 108, 100, 0
L_str_615:
    .byte 98, 117, 105, 108, 100, 0
L_str_616:
    .byte 101, 118, 97, 108, 0
L_str_617:
    .byte 101, 118, 97, 108, 0
L_str_618:
    .byte 103, 114, 97, 112, 104, 0
L_str_619:
    .byte 103, 114, 97, 112, 104, 0
L_str_620:
    .byte 114, 117, 110, 0
L_str_621:
    .byte 116, 101, 115, 116, 0
L_str_622:
    .byte 102, 109, 116, 0
L_str_623:
    .byte 101, 120, 112, 108, 97, 105, 110, 0
L_str_624:
    .byte 102, 105, 120, 0
L_str_625:
    .byte 113, 117, 101, 114, 121, 0
L_str_626:
    .byte 113, 117, 101, 114, 121, 0
L_str_627:
    .byte 105, 110, 115, 112, 101, 99, 116, 0
L_str_628:
    .byte 105, 110, 115, 112, 101, 99, 116, 0
L_str_629:
    .byte 99, 111, 110, 116, 101, 120, 116, 0
L_str_630:
    .byte 97, 103, 101, 110, 116, 45, 114, 117, 108, 101, 115, 0
L_str_631:
    .byte 112, 114, 111, 102, 105, 108, 101, 0
L_str_632:
    .byte 97, 117, 100, 105, 116, 45, 100, 101, 112, 115, 0
L_str_633:
    .byte 97, 100, 100, 0
L_str_634:
    .byte 98, 114, 105, 100, 103, 101, 0
L_str_635:
    .byte 112, 117, 98, 108, 105, 115, 104, 0
L_str_636:
    .byte 117, 112, 100, 97, 116, 101, 0
L_str_637:
    .byte 97, 117, 100, 105, 116, 45, 99, 97, 112, 115, 0
L_str_638:
    .byte 114, 112, 99, 0
L_str_639:
    .byte 108, 115, 112, 0

.section .note.GNU-stack,"",@progbits
