.model small
.stack 100h
.data
msg1 db "Enter a character: $"
msg2 db 13,10,"The ASCII code in binary is: $"
msg3 db 13,10,"The number of 1 bit is: $"
count db 0

.code
main proc
;;;;INITIALIZE DATA;;;;;;;;;;;;
    mov ax,@data
    mov ds,ax
;;;;;MSG1 PRINT;;;;;;;;;;;;;;
    mov dx,offset msg1
    mov ah,09H
    int 21h
;;;;;;;;;;INPUT;;;;;;;;;;;
    mov ah,1
    int 21h
    mov bl,al  ;STORE IN BL
;;;;;;;;MSG2 PRINT;;;;;;;;
    mov dx,offset msg2
    mov ah,09H
    int 21h

    mov cx,8
    mov count,0
;;;;;;;;;;;;;shift to left;;;;;;;;;;
nextbit:
    shl bl,1
    jc one
    mov dl,'0'
    jmp print
;;;;;;;ones;;;;;;;;;;;;;;
one:
    mov dl,'1'
    inc count
;;;;;;;;;;;;;;;print binary;;;;;;;;;;
print:
    mov ah,2
    int 21h
    loop nextbit
;;;;;;;;;;;;;print msg3;;;;;;;;
    mov dx,offset msg3
    mov ah,9
    int 21h
;;;;;;;;;no of ones;;;;;;;;;;;;;;
    mov dl,count
    add dl,'0'
    mov ah,2
    int 21h

    mov ah,4ch
    int 21h
main endp
end main

