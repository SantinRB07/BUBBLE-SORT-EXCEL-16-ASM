.DATA
    ; Array original: [10, 21, 3, 40, 5]
    NUM1 = $000A
    NUM2 = $0015
    NUM3 = $0003
    NUM4 = $0028
    NUM5 = $0005

.CODE
    ; Inicializa array na RAM em @0000-@0004
    LOAD R0 NUM1
    STORE R0 @0000
    LOAD R0 NUM2
    STORE R0 @0001
    LOAD R0 NUM3
    STORE R0 @0002
    LOAD R0 NUM4
    STORE R0 @0003
    LOAD R0 NUM5
    STORE R0 @0004

    LOAD R1 #4          ; R1 = n-1 = 4
    LOAD R2 #0          ; R2 = i (contador externo)

OUTER_LOOP:
    LOAD R3 #0          ; R3 = j (ponteiro/indice interno)

INNER_LOOP:
    ; Carrega elementos adjacentes
    LOAD R4 R3          ; R4 = array[j]
    INC R3
    LOAD R5 R3          ; R5 = array[j+1]
    ; Backup para swap
    TRAN R4 R6          ; R6 = array[j]
    TRAN R5 R7          ; R7 = array[j+1]
    ; Compara: [j+1] - [j]
    ; Se nao ha borrow (CF=0): [j+1] >= [j], ordem OK, pula swap
    ; Se ha borrow (CF=1): [j+1] < [j], precisa trocar
    CLC
    SUB R5 R4           ; R5 = [j+1] - [j]
    JLT NO_SWAP         ; CF=0 -> sem borrow -> [j+1]>=[j] -> nao troca

    ; Swap: troca array[j] e array[j+1]
    DEC R3
    STORE R7 R3         ; mem[j] = [j+1]
    INC R3
    STORE R6 R3         ; mem[j+1] = [j]

NO_SWAP:
    ; Verifica fim do laco interno: (j+1) - (n-1)
    ; Se CF=0 (sem borrow): j+1 >= n-1 -> sai
    ; Se CF=1 (borrow): j+1 < n-1 -> continua
    TRAN R3 R8
    CLC
    SUB R8 R1           ; R8 = (j+1) - (n-1)
    JLT DONE_INNER      ; CF=0 -> j+1 >= n-1 -> sai do laco interno
    JMP INNER_LOOP      ; CF=1 -> continua

DONE_INNER:
    INC R2              ; i++
    ; Verifica fim do laco externo: i - (n-1)
    ; Se CF=0: i >= n-1 -> fim do sort
    ; Se CF=1: i < n-1 -> continua
    TRAN R2 R8
    CLC
    SUB R8 R1           ; R8 = i - (n-1)
    JLT DONE            ; CF=0 -> i >= n-1 -> fim
    JMP OUTER_LOOP      ; CF=1 -> continua

DONE:
    JMP DONE
