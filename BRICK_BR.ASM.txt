.model small
.stack 100h

.data
    ; --- Game Variables ---
    ballX       db 40
    ballY       db 15
    b_dir_x     db 1
    b_dir_y     db -1
    
    paddleX     db 35
    paddleY     db 22
    p_width     db 8
    
    score       dw 0
    lives       db 3
    highScore dw 0      ; Stores the best score
    bricks_left db 10 ; changed from 10 to 40 (10 bricks* 4 chars)
    
    ; --- Brick Matrix (1 = exists, 0 = broken) ---
    ; we need larger array to track each individual '#'
    brick_arr   db 40 dup(1) ; 40 individual '#' hits
    
    msgHiScore db 'HIGH SCORE: $'
    msgWin      db 13,10,'YOU WIN! Game Over.$'
    msgLose     db 13,10,'GAME OVER! You lost all lives.$'
    msgStart    db 'PRESS SPACE TO START$'
    msgScore db 'SCORE: $'
    msgLiveLabel db 'liVES: $'
    msgRestart db 'PRESS R TO RESTART OR ANY KEY TO EXIT$'

.code
main proc
    mov ax, @data
    mov ds, ax

    ; 1. Initialize Video Mode
    mov ah, 0
    mov al, 3
    int 10h

    ; 2. Initial Setup
    call ClearScreen
    call DrawWallsProc 
    call DrawBricksProc

    ; 3. Draw 'Press Space' Message
    mov dh, 12       
    mov dl, 30
    call SetCursor
    lea dx, msgStart 
    mov ah, 09h
    int 21h

WaitStart:
    mov ah, 00h      
    int 16h
    cmp al, 32       
    jne WaitStart    

    call ClearScreen 
    call DrawWallsProc ; Redraw walls after clear
    call DrawBricksProc ; Redraw bricks after clear
    ; --- THE MISSING FIX ---
    jmp GameLoop    ; <--- ADD THIS! This forces the code to the game
                    ; instead of falling into ShowWin/ShowGameOver below.

GameLoop:
    call EraseBallProc
    call ErasePaddleProc
    call ReadInputProc    
    call MoveBallProc
    
    ; Logic checks
    cmp lives, 0
    jle ShowGameOver

    cmp bricks_left, 0
    ;jne KeepGoing
    je ShowWin
KeepGoing:

    call DrawBallProc
    call DrawPaddleProc

    mov dh, 0        
    mov dl, 0       
    call SetCursor
    call DisplayScore
     
    call DisplayLives     
    call DelayProc
    jmp GameLoop       

ShowWin:
    call ClearScreen
    ; Display "YOU WIN!"
    mov dh, 10
    mov dl, 32
    call SetCursor
    lea dx, msgWin
    mov ah, 09h
    int 21h

    ; Display Final Score below it
    mov dh, 12
    mov dl, 32
    call SetCursor
    call DisplayScore   ; Shows final count in the center

    ; 3. Show the Restart prompt
    mov dh, 14
    mov dl, 20
    call SetCursor
    lea dx, msgRestart
    mov ah, 09h
    int 21h

    ; 4. Wait for input ('R' to restart, any other key to exit)
    mov ah, 00h
    int 16h
    cmp al, 'r'
    je ResetGame
    cmp al, 'R'
    je ResetGame

    jmp ExitProgram


ShowGameOver:

    ; --- 1. HIGH SCORE LOGIC ---
    mov ax, score       ; Load current score
    cmp ax, highScore   ; Compare with the record
    jle SkipHSUpdate    ; If score is not higher, skip
    mov highScore, ax   ; Update highScore with current score

SkipHSUpdate:
    call ClearScreen    ; Clear the game board

    ; --- 2. DISPLAY "GAME OVER" ---
    mov dh, 10          ; Row 10
    mov dl, 33          ; Column 33
    call SetCursor
    lea dx, msgLose
    mov ah, 09h
    int 21h

    ; --- 3. DISPLAY CURRENT SCORE ---
    mov dh, 12          ; Row 12
    mov dl, 30          ; Column 30
    call SetCursor
    lea dx, msgScore    ; Assuming you have "Score: $" in .data
    mov ah, 09h
    int 21h
    
    mov ax, score
    call DisplayValue   ; Show the actual number

    ; --- 4. DISPLAY HIGH SCORE ---
    mov dh, 13          ; Row 13 (Right below current score)
    mov dl, 30
    call SetCursor
    lea dx, msgHiScore
    mov ah, 09h
    int 21h
    
    mov ax, highScore
    call DisplayValue   ; Show the high score number

    ; --- 5. RESTART PROMPT ---
    mov dh, 16          ; Row 16
    mov dl, 22
    call SetCursor
    lea dx, msgRestart
    mov ah, 09h
    int 21h

    ; --- 6. WAIT FOR INPUT ---
    mov ah, 00h
    int 16h             ; Wait for key press
    
    cmp al, 'r'
    je ResetGame
    cmp al, 'R'
    je ResetGame

    jmp ExitProgram     ; If any other key, close game

ResetGame:
    ; 1. Reset Basic Variables
    mov score, 0
    mov lives, 3
    mov bricks_left, 10
    mov ballX, 40
    mov ballY, 15
    mov b_dir_y, -1     ; Reset ball direction to move UP
    
    ; 2. Reset the Bricks Array (Set all 10 back to 1)
    mov si, 0
    mov cx, 40
ResetBricksLoop:
    mov brick_arr[si], 1
    inc si
    loop ResetBricksLoop

    ; 3. Jump back to the beginning (Before the Space Start)
    jmp main            ; This will re-initialize the screen and "Press Space"

ExitProgram:
    mov ah, 00h     
    int 16h
    mov ax, 03h     
    int 10h
    mov ah, 4Ch     
    int 21h

main endp

; --- PROCEDURES ---

DisplayScore proc
    lea dx, msgScore
    mov ah, 09h
    int 21h

    mov ax, score
    xor dx, dx          ; Clear DX before division
    mov cx, 10
    div cx              ; AX = Tens, DX = Units
    
    push dx             ; Save the remainder (Units)
    
    ; Print Tens Digit
    mov dl, al          ; AL has the quotient (Tens)
    add dl, '0'
    mov ah, 02h
    int 21h

    ; Print Units Digit
    pop dx              ; Get the remainder (Units)
    mov dl, dl          ; Remainder is in DL part of DX
    add dl, '0'
    mov ah, 02h
    int 21h
    ret
DisplayScore endp

DisplayLives proc
    mov dh, 0        
    mov dl, 65       
    call SetCursor
    
    lea dx, msgLiveLabel
    mov ah, 09h
    int 21h


    mov al, lives
    add al, '0'      
    mov dl, al
    mov ah, 02h
    int 21h
    ret
DisplayLives endp

DrawBricksProc proc
    mov si, 0
    mov dl, 10       
    mov cx, 10       
B_Loop:
    push cx
    push dx          ; Save column
    
    mov dh, 3        ; Brick Row
    call SetCursor
    
    cmp brick_arr[si], 1
    je Draw_Solid
    
    ; Draw Spaces for broken brick
    mov ah, 09h
    mov al, ' '
    mov bl, 0
    mov cx, 4
    int 10h
    jmp B_Done

Draw_Solid:
    ; Draw the actual brick
    mov ah, 09h
    mov al, '#'
    mov bl, 0Dh      ; Pink Color
    mov cx, 4
    int 10h

B_Done:
    pop dx           ; Restore column
    add dl, 6        
    inc si
    pop cx
    loop B_Loop
    ret
DrawBricksProc endp

ReadInputProc proc
    mov ah, 01h      
    int 16h
    jz R_Done        
    
    mov ah, 00h      
    int 16h          

    cmp ah, 4Bh      
    je R_Left
    cmp ah, 4Dh      
    je R_Right
    ret

R_Left:
    cmp paddleX, 2
    jle R_Done
    sub paddleX, 5   
    ret
R_Right:
    cmp paddleX, 68
    jge R_Done
    add paddleX, 5   
R_Done:
    ret
ReadInputProc endp

DrawWallsProc proc
    mov dh, 1        
    mov dl, 0        
    call SetCursor
    mov ah, 09h
    mov al, 205      
    mov bl, 06h      
    mov cx, 80       
    int 10h

    mov dh, 1
L_Wall:
    mov dl, 0
    call SetCursor
    mov ah, 02h
    mov dl, 186      
    int 21h
    inc dh
    cmp dh, 24
    jne L_Wall

    mov dh, 1
R_Wall:
    mov dl, 79
    call SetCursor
    mov ah, 02h
    mov dl, 186      
    int 21h
    inc dh
    cmp dh, 24
    jne R_Wall
    ret
DrawWallsProc endp

MoveBallProc proc
    mov al, b_dir_x
    add ballX, al
    mov al, b_dir_y
    add ballY, al

    cmp ballX, 1      
    jg SkipLX
    jmp M_RevX
SkipLX:

    cmp ballX, 78     
    jl SkipRX
    jmp M_RevX
SkipRX:

    cmp ballY, 2      
    jg SkipTY
    jmp M_RevY
SkipTY:

    cmp ballY, 3     
    jg M_CheckPaddle ; If Y > 3, we are below the bricks, skip to paddle check
    
    ; If we are here, ballY is 3 or less (hitting the brick zone)
    
    mov si, 0
    mov dl, 10
M_BrickCheckLoop:
    mov al, ballX
    cmp al, dl
    jl M_NextB

    mov bl, dl
    add bl, 4
    cmp al, bl
    jg M_NextB
    
    cmp brick_arr[si], 1
    jne M_NextB
    ;;--- hit detected ---
    mov brick_arr[si], 0  
    dec bricks_left
    inc score

    ; ---  Erase the brick from screen immediately ---
    push dx
    mov dh, 3        ; Brick Row
    ; dl already contains the brick's starting column
    call SetCursor
    mov ah, 09h
    mov al, ' '      ; Draw spaces to erase it
    mov bh,0         ; Page 0
    mov bl, 00h      ; Black color
    mov cx, 4        ; Erase all 4 characters
    int 10h
    pop dx

     ; ---  SOUND FOR BRICK  ---
    mov bx, 1193        ; Note: A5
    mov dx, 946         ; Note: C#6 (High Sparkle)
    call PlayChime

    neg b_dir_y
    ;;call DrawBricksProc   
    ret
M_NextB:
    add dl, 6
    inc si
    cmp si, 10
    jl M_BrickCheckLoop

M_CheckPaddle:
    mov al, ballY
    cmp al, paddleY
    jne M_CheckFloor
    mov al, ballX
    cmp al, paddleX
    jl M_CheckFloor
    mov bl, paddleX
    add bl, p_width
    cmp al, bl
    jg M_CheckFloor
    neg b_dir_y
    ; ---  SOUND  ---
    ;mov bx, 2500        ; medium pitch beep
    ;call PlaySound
    ret

M_CheckFloor:
    cmp ballY, 24
    jl M_Done
    dec lives
    ; --- SAD SOUND FOR LOSING LIFE ---
    mov bx, 3000        ; Mid Note
    mov dx, 4500        ; Low Note (Falling effect)
    call PlayChime

    
    mov ballX, 40
    mov ballY, 12
    mov b_dir_y, -1
    ret

M_RevX: 
    neg b_dir_x
    ret
M_RevY: 
    neg b_dir_y
    ret
M_Done:
    ret
MoveBallProc endp

EraseBallProc proc
    mov dh, ballY
    mov dl, ballX
    call SetCursor
    mov ah, 02h
    mov dl, ' '
    int 21h
    ret
EraseBallProc endp

DrawBallProc proc
    mov dh, ballY
    mov dl, ballX
    call SetCursor
    mov ah, 09h
    mov al, 'O'
    mov bl, 0Fh
    mov cx, 1
    int 10h
    ret
DrawBallProc endp

ErasePaddleProc proc
    mov dh, paddleY
    mov dl, 1
    call SetCursor
    mov ah, 09h
    mov al, ' '		; draw spaces
    mov cx, 78		;clear entire width,cx->8(only erase 8 characters(paddle width))
    int 10h
    ret
ErasePaddleProc endp

DrawPaddleProc proc
    mov dh, paddleY
    mov dl, paddleX
    call SetCursor
    mov ah, 09h
    mov al, '='
    mov bl, 0Fh
    mov cx, 8
    int 10h
    ret
DrawPaddleProc endp

SetCursor proc
    mov ah, 02h
    mov bh, 0
    int 10h
    ret
SetCursor endp

ClearScreen proc
    mov ah, 0
    mov al, 3
    int 10h
    ret
ClearScreen endp

DelayProc proc
    mov ah, 00h
    int 1Ah
    mov bx, dx
D_Loop:
    mov ah, 00h
    int 1Ah
    sub dx, bx
    cmp dx, 2
    jl D_Loop
    ret
DelayProc endp

DisplayValue proc
    ; This prints a 2-digit number stored in AX
    push ax
    push dx
    
    mov dl, 10
    div dl              ; AX / 10 -> AL = Quotient, AH = Remainder
    
    mov dl, al
    add dl, '0'         ; Convert first digit to ASCII
    push ax
    mov ah, 02h
    int 21h             ; Print first digit
    
    pop ax
    mov dl, ah
    add dl, '0'         ; Convert second digit to ASCII
    mov ah, 02h
    int 21h             ; Print second digit
    
    pop dx
    pop ax
    ret
DisplayValue endp

; --- Beautiful Sound Procedure ---
; BX = First Note, DX = Second Note
PlayChime proc
    push ax
    push cx

    ; --- Note 1: The "Ding" ---
    mov al, 0B6h
    out 43h, al
    mov ax, 1193        ; Musical Note: E6 (Clear & Sweet)
    out 42h, al
    mov al, ah
    out 42h, al
    in al, 61h
    or al, 03h
    out 61h, al         ; Speaker ON
    
    mov cx, 15     ; Outer loop for longer Note 1(we can reduce it to 5 to keep ball moving while it sounds)

S1: push cx
    mov cx, 0FFFh
L1: loop L1
    pop cx
    loop S1

    ; --- The "Sweetness" Pause (Crucial!) ---
    in al, 61h
    and al, 0FCh        ; Speaker OFF
    out 61h, al
    mov cx, 08FFh       ; Long enough to hear the separation
P1: loop P1

    ; --- Note 2: The "Ling" ---
    in al, 61h
    or al, 03h          ; Speaker ON again
    out 61h, al
    mov ax, 950         ; Musical Note: B6 (Harmony)
    out 42h, al
    mov al, ah
    out 42h, al
    
    mov cx, 20          ; Outer loop for longer Note 2
S2: push cx
    mov cx, 0FFFh
L2: loop L2
    pop cx
    loop S2

    in al, 61h
    and al, 0FCh        ; Speaker OFF
    out 61h, al

    pop cx
    pop ax
    ret
PlayChime endp
end main
