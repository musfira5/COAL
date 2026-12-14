.MODEL SMALL
.STACK 100H
.DATA
    	MSG1 DB 'Enter a string:$'
    	MSG2 DB 13,10,'You Enter:$'
    	STR  DB 100 DUP('$')   ; input buffer
    	LEN  DW 0              ; length counter
.CODE
MAIN PROC
      ;initialize data
    	MOV AX,@DATA
    	MOV DS,AX

        ;Display msg1
    	MOV AH,09H
    	MOV DX,OFFSET MSG1
    	INT 21H

    	;Read string
    	CALL READ_STRING

        ;Display msg2
    	MOV AH,09H
    	MOV DX,OFFSET MSG2
    	INT 21H

    	;Display reversed string
    	CALL DISPLAY_REVERSE

    	;Exit
    	MOV AH,4CH
    	INT 21H
MAIN ENDP

	;Procedure: READ_STRING
	;Reads input until Enter key

READ_STRING PROC
    	MOV SI,OFFSET STR
    	MOV LEN,0

READ_LOOP:
    	MOV AH,01H
    	INT 21H

    	CMP AL,13        ; Check Enter key
    	JE END_READ

    	MOV [SI],AL
    	INC SI
    	INC LEN
    	JMP READ_LOOP

END_READ:
    	RET
READ_STRING ENDP

	;Procedure: DISPLAY_REVERSE
	;Displays string in reverse order

DISPLAY_REVERSE PROC
    	MOV CX,LEN
    	MOV SI,OFFSET STR
    	ADD SI,CX
    	DEC SI            ; point to last character

REV_LOOP:
    	MOV DL,[SI]
    	MOV AH,02H
    	INT 21H
    	DEC SI
    	LOOP REV_LOOP
    	RET
DISPLAY_REVERSE ENDP

END MAIN

