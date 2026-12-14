.model small
.stack 100h

.data
  msg1 db 'Enter a Character: $'
  msg2 db  0Dh,0Ah, 'You entered : $'

.code
    main proc

 ;;;;;;;;;;;;initialize data segment;;;;;;;;;;;;;;
  MOV AX,@data 
  mov ds,ax

  ;;;;;;;;;;;;;;;;display message1;;;;;;;;;;;;;;;;
  mov ah,09
  mov dx,offset msg1
  int 21h

  ;;;;;;;;;;;read one character from keyboard;;;;;;;;;
   mov ah,1
   int 21h
   mov bl,al

   ;;;;;;;;;;print  message 2;;;;;;;;;;;;;;;;;;;;;
   mov ah,09
   mov dx,offset msg2
   int 21h

   ;;;;;;;;;;;;;;print character;;;;;;;;;;;;;;;;;
   mov dl,bl
   mov ah,2
   int 21h

   ;;;;;;;;;;;terminate program;;;;;;;;;;;;;;;;;;;
   mov ah,4ch
   int 21h

    main endp
    end main

