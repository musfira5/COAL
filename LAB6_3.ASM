.MODEL SMALL
.STACK 100H
.DATA
    MSG1 DB 'Enter a binary number (8-bit): $'
    MSG2 DB 0DH,0AH,'Your entered binary is: $'

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG1
    MOV AH, 09H
    INT 21H

    MOV CX, 8
    MOV BL, 0

INPUT_LOOP:
    MOV AH, 01H
    INT 21H          ; Input '0' or '1' with echo
    SUB AL, '0'      ; Convert to 0 or 1
    SHL BL, 1
    OR BL, AL
    LOOP INPUT_LOOP

    LEA DX, MSG2
    MOV AH, 09H
    INT 21H

    MOV CX, 8
DISPLAY_LOOP:
    SHL BL, 1
    JNC ZERO_BIT
    MOV DL, '1'
    JMP PRINT_BIT
ZERO_BIT:
    MOV DL, '0'
PRINT_BIT:
    MOV AH, 02H
    INT 21H
    LOOP DISPLAY_LOOP

    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN
