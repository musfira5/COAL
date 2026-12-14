.MODEL SMALL
.STACK 100H
.DATA
    	MSG1 DB 'Enter a string:$'
    	MSG_PAL DB 13,10,'Yes, it is a palindrome$'
    	MSG_NOT DB 13,10,'No, it is not a palindrome$'
    	MSG_INV DB 13,10,'Invalid input! Only alphabets allowed.$'
    	STR DB 100 DUP(?)
    	LEN DW 0
    	FLAG DB 0          ; 0 = valid, 1 = invalid
.CODE
MAIN PROC
       ;Initialize data
    	MOV AX,@DATA
    	MOV DS,AX

    	;Prompt
    	MOV AH,09H
    	MOV DX,OFFSET MSG1
    	INT 21H

    	;Read input
    	CALL READ_STRING

    	;Check validity
    	CMP FLAG,1
    	JE INVALID_INPUT

    	;Check palindrome
    	CALL CHECK_PALINDROME

    	;Display result
    	CMP FLAG,2
    	JE NOT_PAL

    	MOV AH,09H
    	MOV DX,OFFSET MSG_PAL
    	INT 21H
    	JMP EXIT

NOT_PAL:
    	MOV AH,09H
    	MOV DX,OFFSET MSG_NOT
    	INT 21H
    	JMP EXIT

INVALID_INPUT:
    	MOV AH,09H
    	MOV DX,OFFSET MSG_INV
    	INT 21H

EXIT:
    	MOV AH,4CH
    	INT 21H
MAIN ENDP

	;Procedure: READ_STRING
READ_STRING PROC
    	MOV SI,OFFSET STR
    	MOV LEN,0
    	MOV FLAG,0

READ_LOOP:
    	MOV AH,01H
    	INT 21H

    	CMP AL,13          ; Enter key
    	JE END_READ

    	;Check A-Z
    	CMP AL,'A'
    	JB INVALID
    	CMP AL,'Z'
    	JBE STORE

    	;Check a-z
    	CMP AL,'a'
    	JB INVALID
    	CMP AL,'z'
    	JA INVALID

STORE:
    	MOV [SI],AL
    	INC SI
    	INC LEN
    	JMP READ_LOOP

INVALID:
    	MOV FLAG,1
    	RET

END_READ:
    	RET
READ_STRING ENDP

	;Procedure: CHECK_PALINDROME
	;FLAG = 2 if not palindrome

CHECK_PALINDROME PROC
    	MOV SI,OFFSET STR
    	MOV CX,LEN
    	DEC CX
    	MOV DI,SI
    	ADD DI,CX
    	MOV CX,LEN
    	SHR CX,1           ; compare half

PAL_LOOP:
    	MOV AL,[SI]
    	MOV BL,[DI]
    	CMP AL,BL
    	JNE NOT_MATCH

    	INC SI
    	DEC DI
    	LOOP PAL_LOOP
    	RET

NOT_MATCH:
    	MOV FLAG,2
    	RET
CHECK_PALINDROME ENDP

END MAIN
.omodel
