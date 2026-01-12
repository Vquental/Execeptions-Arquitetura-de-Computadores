; *********************************************************************************
; *
; * FC-UAN
; *
; *********************************************************************************
; *********************************************************************************
; *
; * Module:     ac2021-22-L06a.asm
; * Description : Programa de teste das interrupções com botão (INT0) e RTC (INT1).
; *               Botão (nível) incrementa, RTC (flanco) decrementa 2 unidades.
; *
; *********************************************************************************

; *********************************************************************************
; * Constantes
; *********************************************************************************
OUTPUT      EQU 8000H       ; endereço do porto de saída (display hex).

; *********************************************************************************
; * Stack 
; *********************************************************************************
PLACE       2000H
pilha:      TABLE 100H      ; espaço reservado para a pilha (256 bytes)
fim_pilha:                

; *********************************************************************************
; * Dados
; *********************************************************************************
PLACE       2200H

; Tabela de vectores de interrupção
tab:        WORD    rot0    ; INT0 (botão) - endereço 00H na tabela
            WORD    rot1    ; INT1 (RTC)   - endereço 02H na tabela

; *********************************************************************************
; * Código
; *********************************************************************************
PLACE       0

main:
    ; Inicializa BTE (Base da Tabela de Exceções)
    MOV     BTE, tab
    
    ; Inicializa SP (Stack Pointer)
    MOV     SP, fim_pilha
    
    ; Configurar INT0 como sensível a NÍVEL 1
    ; RCN bits 1-0 = 10 (nível 1)
    MOV     R0, 2           ; 0000 0000 0000 0010b
    MOV     RCN, R0         ; INT0 = nível 1, outros = flanco 0→1
    
    ; Inicializa contador e display
    MOV     R0, 0           ; contador inicial = 0
    MOV     R1, OUTPUT      ; endereço do display
    MOVB    [R1], R0        ; mostra 0 no display
    
    ; Habilita interrupções específicas
    EI0                     ; permite interrupções 0 (botão)
    EI1                     ; permite interrupções 1 (RTC)
    
    ; Habilita interrupções globais
    EI                      ; IE = 1
    
    ; Loop principal (espera por interrupções)
fim:
    JMP     fim

; *********************************************************************************
;* ROTINAS DE INTERRUPÇÃO
; *********************************************************************************

;* -- Rotina de Serviço de Interrupção 0 (Botão - Nível) ---------------------------
;* Executada continuamente enquanto INT0 estiver em nível 1 (botão pressionado)
rot0:
    PUSH    R1              ; guarda registo
    MOV     R1, OUTPUT      ; endereço do display
    ADD     R0, 1           ; incrementa contador
    MOVB    [R1], R0        ; atualiza display
    POP     R1              ; restaura registo
    RFE                     ; retorna da exceção

;* -- Rotina de Serviço de Interrupção 1 (RTC - Flanco) ----------------------------
;* Executada a cada flanco 0→1 do RTC (configuração padrão do RCN)
rot1:
    PUSH    R1
    MOV     R1, OUTPUT
    SUB     R0, 2           ; decrementa 2 unidades
    MOVB    [R1], R0        ; atualiza display
    POP     R1
    RFE