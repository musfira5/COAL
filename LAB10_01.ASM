.MODEL SMALL
.STACK 100H
.DATA
    MSG1 DB 10,13, 'ENTER STRING: $'
    MSG2 DB 10,13, 'THE REVERSE STRING IS : $'
    MSG3 DB 10,13, 'INVALID INPUT. RETYPE AGAIN $'
    MSG4 DB 10,13, 'DO YOU WANT TO CONTINUE? PRESS Y/N: $'
    RETADD DW 0
    ARRAY DB 100 DUP(?)
    T_COUNT DB 0      ; Tracks total characters in the array

.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX

RESTART:
    CALL INPUT_FUNC
    CALL OUTPUT_FUNC

    ;CONTINUE MSG
    MOV AH,09H
    LEA DX,MSG4
    INT 21H

    ;INPUT FROM FOR Y/N

    MOV AH,01H
    INT 21H
    AND AL,0DFH       ; Convert to Uppercase
    CMP AL,'Y'
    JE RESTART

    MOV AH,4CH
    INT 21H
MAIN ENDP

INPUT_FUNC PROC
    POP BX            ; Save Return Address
    MOV RETADD,BX
    
    MOV AH,09H
    LEA DX,MSG1
    INT 21H

    MOV CL,0          ; CL counts characters in CURRENT word
    MOV T_COUNT,0     ; T_COUNT tracks total characters in array
    LEA SI,ARRAY

INPUT1:
    MOV AH,01H
    INT 21H

    CMP AL,0DH        ; ENTER
    JE ENTER_ENCOUNTER
    CMP AL,20H        ; SPACE
    JE SPACE_ENCOUNTER

    ; Validation (A-Z, a-z)
    CMP AL,'A'
    JL INVALID
    CMP AL,'Z'
    JLE VALID
    CMP AL,'a'
    JL INVALID
    CMP AL,'z'
    JLE VALID

INVALID:
    MOV AH,09H
    LEA DX,MSG3
    INT 21H
    JMP INPUT1

VALID:
    PUSH AX           ; Push character to stack
    INC CL
    JMP INPUT1

SPACE_ENCOUNTER:
    CMP CL, 0         ; Check if word is empty
    JE ADD_SPACE
POP_SPACE:
    POP BX            ; Pop word in reverse order
    MOV [SI],BL
    INC SI
    INC T_COUNT
    DEC CL
    JNZ POP_SPACE
ADD_SPACE:
    MOV AL,20H        ; Add the space to the array
    MOV [SI],AL
    INC SI
    INC T_COUNT
    JMP INPUT1

ENTER_ENCOUNTER:
    CMP CL, 0         ; Check if last word is empty
    JE STOP
POP_ENTER:
    POP BX
    MOV [SI],BL
    INC SI
    INC T_COUNT
    DEC CL
    JNZ POP_ENTER

STOP:
    MOV BX,RETADD
    PUSH BX
    RET
INPUT_FUNC ENDP

OUTPUT_FUNC PROC
    POP BX
    MOV RETADD,BX

    MOV AH,09H
    LEA DX,MSG2
    INT 21H

    MOV CH,0          ; Prepare CH for counter
    MOV CL,T_COUNT    ; Load total length
    JCXZ FINISH       ; If string is empty, skip
    
    LEA SI,ARRAY      ; Load SI outside the loop
OUTP:
    MOV DL,[SI]
    MOV AH,02H
    INT 21H
    INC SI
    LOOP OUTP

FINISH:
    MOV BX,RETADD
    PUSH BX
    RET
OUTPUT_FUNC ENDP

END MAIN
