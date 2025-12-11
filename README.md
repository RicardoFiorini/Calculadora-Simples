# Calculadora Simples em Assembly

**Autor:** Ricardo Fiorini Cuato

## 📄 Descrição

Este é um projeto de uma calculadora básica de linha de comando desenvolvida inteiramente em linguagem Assembly (x86-64) para sistemas operacionais baseados em Linux. O programa solicita ao usuário dois números inteiros e uma operação aritmética, calcula e exibe o resultado.

Este projeto foi criado como um exercício prático para aprofundar o entendimento sobre:
- Manipulação de registradores para operações aritméticas.
- Interação com o sistema operacional através de chamadas de sistema (syscalls) para entrada e saída.
- Conversão entre tipos de dados (string ASCII para inteiro e vice-versa).
- Controle de fluxo com saltos condicionais (`jumps`).
- Gerenciamento básico da pilha (`stack`).

## ✨ Funcionalidades

A calculadora suporta as quatro operações aritméticas básicas:
- Adição (+)
- Subtração (-)
- Multiplicação (*)
- Divisão (/)

O programa também inclui uma verificação para evitar a divisão por zero.

## 🛠️ Pré-requisitos

Para compilar e executar este projeto, você precisará de:
- Um sistema operacional Linux de 64 bits.
- O montador **NASM** (Netwide Assembler).
- Um linker, como o **LD** ou o **GCC**.

Você pode instalar as ferramentas em um sistema Debian/Ubuntu com o seguinte comando:
```bash
sudo apt-get update
sudo apt-get install nasm build-essential

## 🚀 Como Compilar e Executar

1.  **Clone o repositório:**
    ```bash
    git clone <url-do-seu-repositorio>
    cd <nome-do-repositorio>
    ```

2.  **Compile o código Assembly com o NASM:**
    Este comando cria um arquivo objeto (`calculadora.o`) com informações de depuração.
    ```bash
    nasm -f elf64 -g -F dwarf calculadora.asm -o calculadora.o
    ```

3.  **Faça o link do arquivo objeto para criar o executável:**
    Este comando usa o `ld` para criar o arquivo executável final.
    ```bash
    ld calculadora.o -o calculadora
    ```

4.  **Execute o programa:**
    ```bash
    ./calculadora
    ```

O programa irá solicitar os números e a operação sequencialmente. Exemplo de uso:
Digite o primeiro numero: 100
Digite o segundo numero: 25
Digite a operacao (+, -, *, /): /
O resultado e: 4

## 📂 Estrutura do Código

O código-fonte `calculadora.asm` está dividido em três seções principais:
- **`.data`**: Contém as variáveis inicializadas, como as strings de texto que são exibidas para o usuário.
- **`.bss`**: Reserva espaço na memória para variáveis não inicializadas, como os buffers que armazenam a entrada do usuário.
- **`.text`**: Contém o código executável, incluindo a lógica principal `_start` e as funções auxiliares para leitura, escrita e conversão de dados.