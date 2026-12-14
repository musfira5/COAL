.MODEL SMALL
.STACK 100H
.DATA                   
     STAR DB '**********', 10,13,'$'
.CODE
MAIN PROC
              ;INITIALIZE DATA
MOV AX,@DATA
MOV DS,AX
               ;LOOP 
MOV CX,10
           ;PRINT LOOP
AB:
   MOV AH,02H
   LEA DX,STAR
   INT 21H
   DEC CX
   JNZ AB
               ;TERMINATE PROGRAM      
MOV AH,4CH
INT 21H
MAIN ENDP
END MAIN
