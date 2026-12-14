.MODEL SMALL
.STACK 100H
.DATA
    MSG1 DB 'ENTER SOME CHARACTERS: $'
    MSG2 DB 0DH,0AH,'Total digits are: $'
    COUNT DB 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG1
    MOV AH, 09H
    INT 21H

    MOV COUNT, 0

INPUT_LOOP:
    MOV AH, 01H
    INT 21H
    CMP AL, 0DH      ; Enter key?
    JE DONE
    CMP AL, '0'
    JB INPUT_LOOP
    CMP AL, '9'
    JA INPUT_LOOP
    INC COUNT
    JMP INPUT_LOOP

DONE:
    LEA DX, MSG2
    MOV AH, 09H
    INT 21H

    MOV DL, COUNT
    ADD DL, '0'
    MOV AH, 02H
    INT 21H

    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN