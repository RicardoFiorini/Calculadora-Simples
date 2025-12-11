; =======================================================
; Autor: Ricardo Fiorini Cuato
; Projeto: Calculadora Simples em Assembly
; Arquitetura: Linux x86-64
; Assembler: NASM
; =======================================================
; Descrição:
; Este programa solicita dois números e uma operação
; (+, -, *, /) ao usuário, calcula o resultado e o
; exibe no terminal.
; =======================================================

section .data
    ; --- Mensagens para o usuário ---
    msg_num1 db 'Digite o primeiro numero: ', 0
    msg_num2 db 'Digite o segundo numero: ', 0
    msg_op   db 'Digite a operacao (+, -, *, /): ', 0
    msg_res  db 'O resultado e: ', 0
    msg_err_div db 'Erro: Divisao por zero!', 0x0a
    newline  db 0x0a

section .bss
    ; --- Buffers para armazenar a entrada do usuário ---
    input1 resb 16          ; Buffer para o primeiro número (string)
    input2 resb 16          ; Buffer para o segundo número (string)
    op     resb 2           ; Buffer para o operador
    result_str resb 16      ; Buffer para o resultado (string)

section .text
    global _start

; Função para imprimir uma string na tela
; Recebe o endereço da string em RDI
_printString:
    push rax
    push rdi
    mov rdx, 0
.count_loop:
    cmp byte [rdi + rdx], 0
    je .end_count
    inc rdx
    jmp .count_loop
.end_count:
    mov rax, 1              ; syscall write
    mov rsi, rdi
    mov rdi, 1              ; stdout
    syscall
    pop rdi
    pop rax
    ret

; Função para ler a entrada do usuário
; Recebe o endereço do buffer em RDI e o tamanho em RSI
_readString:
    mov rax, 0              ; syscall read
    mov rdi, 0              ; stdin
    ; rsi já deve conter o buffer
    mov rdx, 16             ; tamanho máximo da leitura
    syscall
    ret

; Função para converter uma string de dígitos para um inteiro de 64 bits
; Recebe o endereço da string em RDI
; Retorna o número em RAX
_stringToInteger:
    xor rax, rax            ; Zera RAX (acumulador do resultado)
    xor rcx, rcx            ; Zera RCX (ponteiro do caractere)
.loop:
    movzx rdx, byte [rdi + rcx] ; Pega o caractere atual
    cmp rdx, 0x0a           ; Compara com newline (fim da entrada)
    je .done
    cmp rdx, '0'
    jl .done                ; Se for menor que '0', não é um dígito
    cmp rdx, '9'
    jg .done                ; Se for maior que '9', não é um dígito

    sub rdx, '0'            ; Converte caractere ASCII para valor numérico
    imul rax, 10            ; Multiplica o acumulador por 10
    add rax, rdx            ; Adiciona o novo dígito
    inc rcx
    jmp .loop
.done:
    ret

; Função para converter um inteiro de 64 bits para string
; Recebe o número em RAX e o endereço do buffer em RDI
_integerToString:
    mov rcx, rdi            ; Salva o início do buffer
    mov rbx, 10             ; Divisor para extrair dígitos
    add rcx, 15             ; Vai para o fim do buffer
    mov byte [rcx], 0       ; Coloca o terminador nulo
    dec rcx
.loop:
    xor rdx, rdx            ; Zera RDX para a divisão
    div rbx                 ; Divide RAX por 10. Quociente em RAX, resto em RDX
    add rdx, '0'            ; Converte o resto (dígito) para ASCII
    mov [rcx], dl           ; Armazena o dígito no buffer
    dec rcx                 ; Move para a esquerda no buffer
    test rax, rax           ; Se RAX for 0, terminamos
    jnz .loop
    inc rcx                 ; Ajusta o ponteiro para o início do número
    mov rax, rcx            ; Retorna o endereço do início da string
    ret

; =======================================================
; PONTO DE ENTRADA PRINCIPAL
; =======================================================
_start:
    ; --- Solicitar e ler o primeiro número ---
    mov rdi, msg_num1
    call _printString
    mov rsi, input1
    call _readString
    mov rdi, input1
    call _stringToInteger   ; Número convertido fica em RAX
    push rax                ; Salva o primeiro número na pilha

    ; --- Solicitar e ler o segundo número ---
    mov rdi, msg_num2
    call _printString
    mov rsi, input2
    call _readString
    mov rdi, input2
    call _stringToInteger   ; Número convertido fica em RAX
    mov rbx, rax            ; Move o segundo número para RBX

    pop rax                 ; Recupera o primeiro número da pilha para RAX

    ; --- Solicitar e ler a operação ---
    mov rdi, msg_op
    call _printString
    mov rsi, op
    call _readString

    ; --- Realizar a operação ---
    mov cl, byte [op]       ; Pega o caractere da operação

    cmp cl, '+'
    je .addition
    cmp cl, '-'
    je .subtraction
    cmp cl, '*'
    je .multiplication
    cmp cl, '/'
    je .division

    ; Se não for nenhuma, apenas sai (pode adicionar uma msg de erro)
    jmp .exit

.addition:
    add rax, rbx            ; rax = rax + rbx
    jmp .show_result

.subtraction:
    sub rax, rbx            ; rax = rax - rbx
    jmp .show_result

.multiplication:
    imul rax, rbx           ; rax = rax * rbx
    jmp .show_result

.division:
    cmp rbx, 0
    je .div_error           ; Verifica divisão por zero
    xor rdx, rdx            ; Limpa RDX para a divisão
    div rbx                 ; rax = rax / rbx (quociente), rdx = resto
    jmp .show_result

.show_result:
    ; --- Converter resultado para string e imprimir ---
    mov rdi, result_str
    call _integerToString   ; RAX contém o endereço da string resultante
    mov rdi, rax
    call _printString
    mov rdi, newline
    call _printString
    jmp .exit

.div_error:
    mov rdi, msg_err_div
    call _printString
    jmp .exit

.exit:
    mov rax, 60             ; syscall exit
    xor rdi, rdi            ; código de saída 0
    syscall