.MODEL SMALL
.STACK 100H
.DATA
    MSG1 DB 'Number is: $'
    MSG2 DB 0DH,0AH,'Binary is: $'
    NUM DB ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG1
    MOV AH, 09H
    INT 21H

    ; Input hex number (assume 2 digits)
    MOV AH, 01H
    INT 21H
    CALL HEX_TO_BIN
    MOV CL,4
    SHL AL, CL
    MOV NUM, AL

    MOV AH, 01H
    INT 21H
    CALL HEX_TO_BIN
    OR NUM, AL

    MOV DL, NUM          ; Print the entered hex again
    MOV AH, 02H
    INT 21H
    MOV DL, 'H'
    INT 21H

    LEA DX, MSG2
    MOV AH, 09H
    INT 21H

    MOV BL, NUM
    MOV CX, 8

PRINT:
    SHL BL, 1
    JNC Z
    MOV DL, '1'
    JMP P
Z:  MOV DL, '0'
P:  MOV AH, 02H
    INT 21H
    LOOP PRINT

    MOV AH, 4CH
    INT 21H
MAIN ENDP

HEX_TO_BIN PROC
    CMP AL, '9'
    JBE NUMERIC
    SUB AL, 'A'-10
    RET
NUMERIC:
    SUB AL, '0'
    RET
HEX_TO_BIN ENDP

END MAIN
