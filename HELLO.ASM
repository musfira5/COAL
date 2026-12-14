.model small
.stack 100h
.data
    MSG1 DB 'HELLO WORLD!$'
 .code
   MAIN PROC
   ;;;;;INITIALIZE DATA  SEGMENT;;;;;;;;;;;
    MOV AX,@DATA
    MOV DS,AX
    ;;;;;;;;DISPLAY MESSAGE;;;;;;;;;;;;;;;;;;
    MOV AH,09
    MOV DX,OFFSET MSG1
    INT 21H
    ;;;;;;;TERMINATE PROGRAM;;;;;;;;;;;;;;;;;;
    MOV AH,4CH
    INT 21H

   MAIN ENDP
          END MAIN

