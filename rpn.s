.section .rodata
token_delim:
.asciz " \n\t"
plus_string:
.asciz "+"
minus_string:
.asciz "-"
div_string:
.asciz "/"
times_string:
.asciz "*"
prompt_string:
.asciz "> "
assign_string:
.asciz "="
result_string: 
.asciz "%ld\n"
assign_error_string:
.asciz "Incorrect assignment to a variable.\n"
int_tok_error_string:
.asciz "Token not recognized.\n"
operand_error_string:
.asciz "Not enough operators.\n"
underflow_error_string:
.asciz "Not enough operands.\n"

.section .bss
variables: .space 208 # 26 characters
type_stack: .space 4096 
type_ptr: .quad 0
endptr: .space 8

.global main
.section .text
main:
 push %rbp
 movq %rsp, %rbp

.equ lineptr, -8
.equ n, -16
 leaq -24(%rsp), %rsp
 movq $0, lineptr(%rbp)
 movq $0, n(%rbp)

loop_1:
 leaq prompt_string(%rip), %rdi # user prompt
 movq %rsp, %rbx
 andq $-16, %rsp
 call printf@plt
 movq %rbx, %rsp
 movq stdin@GOTPCREL(%rip), %rdx 
 movq (%rdx), %rdx
 leaq n(%rbp), %rsi
 leaq lineptr(%rbp), %rdi
 movq %rsp, %rbx
 andq $-16, %rsp
 call getline@plt
 movq %rbx, %rsp
 cmpq $0, %rax
 jl loop_1_exit # error
 movq lineptr(%rbp), %rdi
 jmp strtok_loop
strtok_loop:
 leaq token_delim(%rip), %rsi
 movq %rsp, %rbx
 andq $-16, %rsp
 call strtok@plt
 movq %rbx, %rsp
 cmpq $0, %rax
 je strtok_loop_exit
 movq %rax, %r12

 leaq plus_string(%rip), %rsi
 movq %r12, %rdi
 movq %rsp, %rbx
 andq $-16, %rsp
 call strcmp@plt
 movq %rbx, %rsp
 cmpq $0, %rax
 jne onto_minus
 cmpq $2, type_ptr(%rip)
 jl underflow_error
 popq %rbx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rbx_plus
 movq variables(, %rbx, 8), %rbx
skip_lookup_rbx_plus:
 popq %rcx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rcx_plus
 movq variables(, %rcx, 8), %rcx
skip_lookup_rcx_plus:
 addq %rbx, %rcx
 pushq %rcx
 movq type_ptr(%rip), %r14
 movb $0, type_stack(%r14)
 addq $1, type_ptr(%rip)
 jmp next_tok

onto_minus:
 leaq minus_string(%rip), %rsi
 movq %r12, %rdi
 movq %rsp, %rbx
 andq $-16, %rsp
 call strcmp@plt
 movq %rbx, %rsp
 cmpq $0, %rax
 jne onto_times
 cmpq $2, type_ptr(%rip)
 jl underflow_error # error
 popq %rbx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rbx_minus
 movq variables(, %rbx, 8), %rbx
skip_lookup_rbx_minus:
 popq %rcx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rcx_minus
 movq variables(, %rcx, 8), %rcx
skip_lookup_rcx_minus:
 subq %rbx, %rcx
 pushq %rcx
 movq type_ptr(%rip), %r14
 movb $0, type_stack(%r14)
 addq $1, type_ptr(%rip)
 jmp next_tok

onto_times:
 leaq times_string(%rip), %rsi
 movq %r12, %rdi
 movq %rsp, %rbx
 andq $-16, %rsp
 call strcmp@plt
 movq %rbx, %rsp
 cmpq $0, %rax
 jne onto_div
 cmpq $2, type_ptr(%rip)
 jl underflow_error
 popq %rbx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rbx_times
 movq variables(, %rbx, 8), %rbx
skip_lookup_rbx_times:
 popq %rcx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rcx_times
 movq variables(, %rcx, 8), %rcx
skip_lookup_rcx_times:
 imulq %rbx, %rcx
 pushq %rcx
 movq type_ptr(%rip), %r14
 movb $0, type_stack(%r14)
 addq $1, type_ptr(%rip)
 jmp next_tok

onto_div:
 leaq div_string(%rip), %rsi
 movq %r12, %rdi
 movq %rsp, %rbx
 andq $-16, %rsp
 call strcmp@plt
 movq %rbx, %rsp
 cmpq $0, %rax
 jne onto_assign
 cmpq $2, type_ptr(%rip)
 jl underflow_error
 popq %rbx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rbx_div
 movq variables(, %rbx, 8), %rbx
skip_lookup_rbx_div:
 popq %rax
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_rax_div
 movq variables(, %rax, 8), %rax
skip_lookup_rax_div:
 cqto
 idivq %rbx
 pushq %rax
 movq type_ptr(%rip), %r14
 movb $0, type_stack(%r14)
 addq $1, type_ptr(%rip)
 jmp next_tok

onto_assign:
 leaq assign_string(%rip), %rsi
 movq %r12, %rdi
 movq %rsp, %rbx
 andq $-16, %rsp
 call strcmp@plt
 movq %rbx, %rsp
 cmpq $0, %rax
 jne onto_check_var
 popq %rbx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r14
 cmpq $1, %r14
 jne assignment_error
 movq %rbx, %r13
 popq %rcx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $0, %r15
 jne assignment_error
 movq %rcx, variables(, %r13, 8)
 pushq %rcx
 movq type_ptr(%rip), %r14
 movb $0, type_stack(%r14)
 addq $1, type_ptr(%rip)
 jmp next_tok

onto_check_var:
 movzbq (%r12), %r13
 cmpq $97, %r13
 jl onto_int
 cmpq $122, %r13
 jg onto_int
 movzbq 1(%r12), %r14 # check second char
 cmpq $0, %r14  
 jne onto_int
 jmp onto_var

onto_var:
 subq $97, %r13
 pushq %r13
 movq type_ptr(%rip), %r14
 movb $1, type_stack(%r14)
 addq $1, type_ptr(%rip)
 jmp next_tok

onto_int:
 movq %r12, %rdi
 leaq endptr(%rip), %rsi
 movq $10, %rdx
 movq %rsp, %rbx
 andq $-16, %rsp
 call strtol@plt
 movq %rbx, %rsp
 movq endptr(%rip), %r14
 cmpb $0, (%r14)
 jne bad_token
 pushq %rax
 movq type_ptr(%rip), %r14
 movb $0, type_stack(%r14)
 addq $1, type_ptr(%rip)
 jmp next_tok

next_tok:
 movq $0, %rdi
 jmp strtok_loop
strtok_loop_exit:
 cmpq $0, type_ptr(%rip)
 je loop_1
 popq %rcx
 subq $1, type_ptr(%rip)
 movq type_ptr(%rip), %r14
 movzbq type_stack(%r14), %r15
 cmpq $1, %r15
 jne skip_lookup_result
 movq variables(, %rcx, 8), %rcx
skip_lookup_result:
 movq $0, type_ptr(%rip)
 leaq result_string(%rip), %rdi
 movq %rcx, %rsi
 movq %rsp, %r13
 andq $-16, %rsp
 call printf@plt
 movq %r13, %rsp
 jmp loop_1
 
loop_1_exit:
 movq lineptr(%rbp), %rdi
 movq %rsp, %rbx
 andq $-16, %rsp
 call free@plt
 movq %rbp, %rsp
 popq %rbp
 movq $0, %rax
 ret

assignment_error:
 leaq -24(%rbp), %rsp
 movq $0, type_ptr(%rip)
 movq stderr@GOTPCREL(%rip), %rdi
 movq (%rdi), %rdi
 leaq assign_error_string(%rip), %rsi
 movq %rsp, %rbx
 andq $-16, %rsp
 call fprintf@plt
 movq %rbx, %rsp
 jmp loop_1

bad_token:
 leaq -24(%rbp), %rsp
 movq $0, type_ptr(%rip)
 movq stderr@GOTPCREL(%rip), %rdi
 movq (%rdi), %rdi
 leaq int_tok_error_string(%rip), %rsi
 movq %rsp, %rbx
 andq $-16, %rsp
 call fprintf@plt
 movq %rbx, %rsp
 jmp loop_1

problem:
 jmp underflow_error

underflow_error:
 leaq -24(%rbp), %rsp
 movq $0, type_ptr(%rip)
 movq stderr@GOTPCREL(%rip), %rdi
 movq (%rdi), %rdi
 leaq underflow_error_string(%rip), %rsi
 movq %rsp, %rbx
 andq $-16, %rsp
 call fprintf@plt
 movq %rbx, %rsp
 jmp loop_1
