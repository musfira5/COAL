.MODEL SMALL
.STACK 100H
.DATA
  MSG4 DB 'WELCOME TO ASSEMBELY LANGUAGE', 0Dh,0Ah,' THIS IS YOUR SECOND PROGRAM $'
.CODE
  MAIN PROC
;;;;;;;;;;;;;;;;;INITIALIZE DATA SEGMENT;;;;;;;;;;;;;;;;;;;;;;;
  MOV AX,@DATA
  MOV DS,AX
;;;;;;;;;;;;;;;;;DISPLAY MESSAGE;;;;;;;;;;;;;;;;;;;;;;;;;;
  MOV AH,09
  MOV DX,OFFSET MSG4
  INT 21H
;;;;;;;;;;;;;;;;;TERMINATE PROGRAM;;;;;;;;;;;;;;;;;;;;;;
  MOV AH,4CH
  INT 21H
  MAIN ENDP
  END MAIN
  
