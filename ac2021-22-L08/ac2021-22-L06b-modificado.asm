; *********************************************************************************
; *
; * FC-UAN
; *
; *********************************************************************************
; *********************************************************************************
; *
; * Module: 	ac2021-22-L06b.asm
; * Description : Programa de processos cooperativos com interrupção do RTC.
; *
; *********************************************************************************

; *********************************************************************************
; * Constantes
; *********************************************************************************
ON      EQU 1
OFF     EQU 0
INPUT   EQU 8000H
OUTPUT  EQU 8000H

; *********************************************************************************
; * Stack 
; *********************************************************************************
PLACE       1000H
pilha:      TABLE 100H
fim_pilha:                

; *********************************************************************************
; * Dados
; *********************************************************************************
PLACE       1200H
sinal_rtc:  WORD    OFF     ; variável compartilhada

; Tabela de interrupções
PLACE       1400H
tab:        WORD    rot_int0

; *********************************************************************************
; * Código
; *********************************************************************************
PLACE       0

main:
    MOV     BTE, tab        ; inicializa BTE
    MOV     SP, fim_pilha   ; inicializa SP
    
    ; Configurações iniciais
    MOV     R9, INPUT
    MOV     R10, OUTPUT
    MOV     R5, 1
    MOV     R6, 1
    MOV     R8, 0
    MOV     R7, OFF
    
    ; Mostra 0 no display
    MOVB    [R10], R8
    
    ; Habilita interrupções
    EI0
    EI
    
ciclo:
    CALL    P1
    CALL    P2
    JMP     ciclo

; *********************************************************************************
;* ROTINA DE INTERRUPÇÃO
; *********************************************************************************

rot_int0:
    PUSH    R0
    PUSH    R1
    
    ; Sinaliza que RTC ativou
    MOV     R0, ON
    MOV     R1, sinal_rtc
    MOV     [R1], R0
    
    POP     R1
    POP     R0
    RFE

; *********************************************************************************
;* PROCESSO P1 (BOTÃO)
; *********************************************************************************

P1:
    CMP     R5, 1
    JZ      P1_1
    CMP     R5, 2
    JZ      P1_2
sai_P1:
    RET

P1_1:
    MOVB    R0, [R9]
    BIT     R0, 1
    JZ      sai_P1
    MOV     R7, ON
    MOV     R5, 2
    JMP     sai_P1

P1_2:
    MOVB    R0, [R9]
    BIT     R0, 1
    JNZ     sai_P1
    MOV     R7, OFF
    MOV     R5, 1
    JMP     sai_P1

; *********************************************************************************
;* PROCESSO P2 (RTC VIA INTERRUPÇÃO)
; *********************************************************************************

P2:
    CMP     R6, 1
    JZ      P2_1
    CMP     R6, 2
    JZ      P2_2
sai_P2:
    RET

P2_1:
    ; Lê variável compartilhada
    MOV     R1, sinal_rtc
    MOV     R0, [R1]
    CMP     R0, OFF
    JZ      sai_P2          ; se OFF, sai
    
    ; RTC ativou - limpa variável
    MOV     R0, OFF
    MOV     [R1], R0
    
    MOV     R6, 2           ; muda estado
    
    ; Verifica se pode incrementar
    CMP     R7, ON
    JNZ     sai_P2
    
    ; Incrementa e atualiza display
    ADD     R8, 1
    MOVB    [R10], R8
    JMP     sai_P2

P2_2:
    ; Estado de transição - volta ao estado 1
    MOV     R6, 1
    JMP     sai_P2