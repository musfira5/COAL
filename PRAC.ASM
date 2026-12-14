.MODEL SMALL
.STACK 100H
.DATA
   MSG2 DB 'MUSFIRA$'
.CODE
    MAIN PROC
    ;;;;;;;;;;;INITIALIZE DATA SEGMENT ;;;;;;;;;;;
    MOV AX,@DATA
    MOV DS,AX
    ;;;;;;;;;;;DISPLAY MESSAGE;;;;;;;;;;;;;;;;
    MOV AH,09
    MOV DX,OFFSET MSG2
    INT 21H
    ;;;;;;;;;;;TERMINATE PEOGRAM;;;;;;;;;;;;;;
    MOV AH,4CH
    INT 21H

    MAIN ENDP
       END MAIN
