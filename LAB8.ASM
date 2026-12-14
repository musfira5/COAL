.MODEL SMALL
.STACK 100H

.DATA
    MSG1 DB 'ENTER HEX NUMBER: $'
    MSG2 DB 10, 13, 'YOUR VALUE IS: $'

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

;---------------- INPUT MESSAGE ----------------
    MOV AH, 09H
    LEA DX, MSG1
    INT 21H

;---------------- INPUT HEX ----------------
    XOR BX, BX        ; BX will store hex value
    MOV SI, 4         ; LOOP COUNTER for 4 hex digits

INPUT:
    MOV AH, 01H
    INT 21H           ; read char

    ; Convert input character to numeric value
    CMP AL, '0'
    JB INVALID_INPUT
    CMP AL, '9'
    JBE DIGIT
    CMP AL, 'A'
    JB INVALID_INPUT
    CMP AL, 'F'
    JBE A_TO_F
    CMP AL, 'a'
    JB INVALID_INPUT
    CMP AL, 'f'
    JBE a_TO_f
    JMP INVALID_INPUT

DIGIT:
    SUB AL, '0'       ; Convert ASCII '0'-'9' to 0-9
    JMP ADD_TO_BX

A_TO_F:
    SUB AL, 'A' - 10  ; Convert ASCII 'A'-'F' to 10-15
    JMP ADD_TO_BX

a_TO_f:
    SUB AL, 'a' - 10  ; Convert ASCII 'a'-'f' to 10-15
    JMP ADD_TO_BX

ADD_TO_BX:
    SHL BX, 4         ; Shift left to make space for new digit
    OR BX, AX         ; Add new digit to BX
    DEC SI
    JNZ INPUT
    JMP DISPLAY

INVALID_INPUT:
    ; Handle invalid input (optional)
    JMP INPUT

;---------------- OUTPUT MESSAGE ----------------
DISPLAY:
    MOV AH, 09H
    LEA DX, MSG2
    INT 21H

;---------------- DISPLAY HEX ----------------
    MOV SI, 4         ; Reset loop counter for displaying digits
    MOV CX, 16        ; We need to display up to 16 bits

DISPLAY_HEX:
    SHL BX, 1         ; Shift left to get the next digit
    MOV DL, BL
    AND DL, 0FH       ; Mask to get the last 4 bits

    CMP DL, 9
    JBE PRINT_DIGIT
    ADD DL, 7         ; Adjust for A-F

PRINT_DIGIT:
    ADD DL, '0'       ; Convert to ASCII
    MOV AH, 02H
    INT 21H

    DEC SI
    JNZ DISPLAY_HEX

;---------------- EXIT ----------------
    MOV AH, 4CH
    INT 21H

MAIN ENDP
END MAIN


