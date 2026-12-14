.MODEL SMALL
.STACK 100H
.DATA
    	MSG1 DB 'Enter 8-bit binary number:$'
    	MSG2 DB 13,10,'Binary number is:$'
    	MSG3 DB 13,10,'Reversed binary is:$'
    	BIN DB 8 DUP(?)        ; store binary bits
    	REV DB 8 DUP(?)        ; store reversed bits
.CODE
MAIN PROC
       ;initialize data;
    	MOV AX,@DATA
        MOV DS,AX

        ;input user ;
    	MOV AH,09H
    	MOV DX,OFFSET MSG1
    	INT 21H

    	;Read binary
    	CALL READ_BINARY

    	;Display original binary
    	MOV AH,09H
    	MOV DX,OFFSET MSG2
    	INT 21H
    	CALL DISPLAY_BINARY

    	;Reverse binary
    	CALL REVERSE_BINARY

    	;Display reversed binary
    	MOV AH,09H
    	MOV DX,OFFSET MSG3
    	INT 21H
    	CALL DISPLAY_REVERSED

    	;Exit
    	MOV AH,4CH
    	INT 21H
MAIN ENDP

	;Procedure: READ_BINARY

READ_BINARY PROC
    	MOV CX,8
    	MOV SI,OFFSET BIN

READ_LOOP:
    	MOV AH,01H
    	INT 21H
    	MOV [SI],AL
    	INC SI
    	LOOP READ_LOOP
    	RET
READ_BINARY ENDP

	;Procedure: DISPLAY_BINARY

DISPLAY_BINARY PROC
    	MOV CX,8
    	MOV SI,OFFSET BIN

DISP_LOOP:
    	MOV DL,[SI]
    	MOV AH,02H
    	INT 21H
    	INC SI
    	LOOP DISP_LOOP
    	RET
DISPLAY_BINARY ENDP

	;Procedure: REVERSE_BINARY

REVERSE_BINARY PROC
    	MOV SI,OFFSET BIN
    	MOV DI,OFFSET REV
    	ADD SI,7
    	MOV CX,8

REV_LOOP:
    	MOV AL,[SI]
    	MOV [DI],AL
    	DEC SI
    	INC DI
    	LOOP REV_LOOP
    	RET
REVERSE_BINARY ENDP

	;Procedure: DISPLAY_REVERSED

DISPLAY_REVERSED PROC
    	MOV CX,8
    	MOV SI,OFFSET REV

DISP_REV:
    	MOV DL,[SI]
    	MOV AH,02H
    	INT 21H
    	INC SI
    	LOOP DISP_REV
    	RET
DISPLAY_REVERSED ENDP

END MAIN
