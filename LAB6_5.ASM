.MODEL SMALL
.STACK 100H
.DATA
    MSG1 DB 'Your signed number is: -15',0DH,0AH,'$'
    MSG2 DB 'Its binary is: $'
    MSG3 DB 0DH,0AH,'Its binary in REVERSE order is: $'

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; Print "Your signed number is: -15"
    LEA DX, MSG1
    MOV AH, 09H
    INT 21H

    ; Print "Its binary is: "
    LEA DX, MSG2
    MOV AH, 09H
    INT 21H

    ; Load -15 in BL (two's complement: 11110001)
    MOV BL, -15
    MOV BH, BL              ; Save copy for reverse

    ; ============= Normal Binary using SHL =============
    MOV CX, 8
NORMAL_LOOP:
    SHL BL, 1
    JC ONE_N
    MOV DL, '0'
    JMP PRINT_N
ONE_N:
    MOV DL, '1'
PRINT_N:
    MOV AH, 02H
    INT 21H
    LOOP NORMAL_LOOP

    ; ============= Reverse Binary =============
    LEA DX, MSG3
    MOV AH, 09H
    INT 21H

    MOV BL, BH              ; Restore original value
    MOV CX, 8
REVERSE_LOOP:
    SHR BL, 1
    JC ONE_R
    MOV DL, '0'
    JMP PRINT_R
ONE_R:
    MOV DL, '1'
PRINT_R:
    MOV AH, 02H
    INT 21H
    LOOP REVERSE_LOOP

    ; Save ASCII of '-' in BL as required
    MOV BL, '-'

    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN