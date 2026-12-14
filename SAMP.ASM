; Brick Breaker Game in 8086 Assembly
; Assemble with: nasm -f bin brickbreaker.asm -o brickbreaker.com
; Or TASM: tasm brickbreaker.asm / brickbreaker / brickbreaker.com

.model small
.code
.stack  100h

start:
    jmp init

; Variables
old_int9    dd ?        ; Old keyboard interrupt
old_int1c   dd ?        ; Old timer interrupt

paddle_x    dw 140      ; Paddle center X (320x200 screen)
ball_x      dw 160
ball_y      dw 180
ball_dx     dw 2
ball_dy     dw -2
ball_active db 0        ; 0 = attached to paddle, 1 = moving

lives       db 3
score       dw 0
seconds     dw 120      ; 2 minutes = 120 seconds
game_over   db 0

brick_rows  equ 5
brick_cols  equ 10
brick_width equ 30
brick_height equ 10

bricks db brick_rows * brick_cols dup(1)  ; 1 = alive, 0 = destroyed

msg_score   db 'Score: $'
msg_lives   db 'Lives: $'
msg_time    db 'Time: $'
msg_gameover db 'GAME OVER$'
msg_win     db 'YOU WIN!$'
msg_press   db 'Press any key to start$'

; ===================================
; Initialization
; ===================================
init:
    mov ax, 0013h       ; Set 320x200 256-color mode
    int 10h

    call draw_bricks
    call draw_paddle
    call draw_ball
    call draw_hud

    ; Install keyboard handler
    cli
    mov ax, 3509h
    int 21h
    mov word ptr [old_int9], bx
    mov word ptr [old_int9+2], es

    mov dx, offset key_handler
    mov ax, 2509h
    int 21h

    ; Install timer handler (every ~55ms, but we use INT 1Ch)
    mov ax, 351Ch
    int 21h
    mov word ptr [old_int1c], bx
    mov word ptr [old_int1c+2], es

    mov dx, offset timer_handler
    mov ax, 251Ch
    int 21h
    sti

    ; Wait for any key to start
    mov dx, offset msg_press
    call print_centered
    mov ah, 00h
    int 16h

main_loop:
    cmp [game_over], 1
    je end_game

    ; Move ball if active
    cmp [ball_active], 1
    jne skip_ball_move

    call move_ball
    call check_collisions

skip_ball_move:
    call delay_short
    jmp main_loop

end_game:
    call restore_interrupts
    mov ax, 0003h       ; Text mode
    int 10h

    cmp [lives], 0
    je show_gameover
    mov dx, offset msg_win
    jmp show_end
show_gameover:
    mov dx, offset msg_gameover
show_end:
    mov ah, 09h
    int 21h

    mov ax, 4C00h
    int 21h

; ===================================
; Draw Functions
; ===================================
draw_paddle:
    mov ax, 0A000h
    mov es, ax
    mov cx, [paddle_x]
    sub cx, 30          ; Paddle width 60
    mov dx, 180         ; Y position
    mov al, 1           ; Blue color
    mov bx, 60          ; Width
paddle_loop:
    mov di, cx
mov ax, dx      ; AX = DX
mov bx, 320     ; BX = 320
mul bx          ; DX:AX = AX * BX
add di, ax 
;    add di, dx * 320
    mov es:[di], al
    inc cx
    dec bx
    jnz paddle_loop
    ret

draw_ball:
    mov ax, 0A000h
    mov es, ax
    mov cx, [ball_x]
    mov dx, [ball_y]
    mov al, 4           ; Red
    mov di, cx
mov ax, dx      ; AX = DX
mov bx, 320     ; BX = 320
mul bx          ; DX:AX = AX * BX
add di, ax 
 ;   add di, dx*320
    mov es:[di], al
    ret

draw_bricks:
    mov ax, 0A000h
    mov es, ax
    mov bx, 0           ; Brick index
    mov dx, 30          ; Starting Y
    mov si, 0           ; Row
brick_row_loop:
    mov di, 20          ; Starting X
    mov cx, 0           ; Column
brick_col_loop:
    cmp bricks[bx], 1
    jne brick_skip
    push bx
    mov al, bl
    and al, 7
    add al, 9           ; Colors 9-15
    mov bx, di
    call fill_rect      ; bx=X, dx=Y, al=color
    pop bx
brick_skip:
    add di, brick_width + 2
    inc cx
    inc bx
    cmp cx, brick_cols
    jl brick_col_loop
    add dx, brick_height + 2
    inc si
    cmp si, brick_rows
    jl brick_row_loop
    ret

fill_rect:
    push cx
    push dx
    mov cx, brick_width
fill_x:
    push cx
    mov cx, brick_height
    mov di, bx
mov ax, dx      ; AX = DX
mov bx, 320     ; BX = 320
mul bx          ; DX:AX = AX * BX
add di, ax 
;    add di, dx*320
fill_y:
    mov es:[di], al
    add di, 320
    loop fill_y
    pop cx
    inc bx
    loop fill_x
    pop dx
    pop cx
    ret

draw_hud:
    mov ax, 0003h
    int 10h             ; Temp text mode for printing

    mov dx, 0
    mov ah, 02h
    int 10h             ; Cursor top-left

    mov dx, offset msg_score
    mov ah, 09h
    int 21h
    mov ax, [score]
    call print_number

    mov dl, ' '
    mov ah, 02h
    int 21h

    mov dx, offset msg_lives
    mov ah, 09h
    int 21h
    mov al, [lives]
    add al, '0'
    mov ah, 02h
    int 21h

    mov dl, ' '
    mov ah, 02h
    int 21h

    mov dx, offset msg_time
    mov ah, 09h
    int 21h
    mov ax, [seconds]
    call print_time

    mov ax, 0013h
    int 10h             ; Back to graphics
    ret

print_number:
    mov bx, 10
    xor cx, cx
pn1: xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz pn1
pn2: pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop pn2
    ret

print_time:
    mov bx, 60
    xor dx, dx
    div bx              ; AX = minutes, DX = seconds
    push dx
    add al, '0'
    mov ah, 02h
    int 21h
    mov dl, ':'
    int 21h
    pop ax
    mov bl, 10
    xor dx, dx
    div bl
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    add dl, ah
    int 21h
    ret

print_centered:
    mov ah, 09h
    int 21h
    ret

; ===================================
; Game Logic
; ===================================
move_ball:
    ; Erase old ball
    mov ax, 0A000h
    mov es, ax
    mov di, [ball_x]
mov ax, [ball_y]   ; load ball_y into AX
mov bx, 320
mul bx             ; AX = ball_y * 320
add di, ax 
 ;   add di, [ball_y]*320
    mov byte ptr es:[di], 0

    mov ax, [ball_dx]
    add [ball_x], ax
    mov ax, [ball_dy]
    add [ball_y], ax

    ; Boundary checks
    cmp [ball_x], 5
    jl reverse_dx
    cmp [ball_x], 315
    jg reverse_dx
    cmp [ball_y], 5
    jl reverse_dy
    cmp [ball_y], 195
    jg ball_miss

    call draw_ball
    ret

reverse_dx:
    neg word ptr [ball_dx]
    ret
reverse_dy:
    neg word ptr [ball_dy]
    ret

ball_miss:
    dec [lives]
    mov [ball_active], 0
    mov [ball_x], 160
    mov [ball_y], 180
    mov [paddle_x], 140
    call draw_paddle
    call draw_ball
    call draw_hud
    cmp [lives], 0
    je gameover_end
    ret
gameover_end:
    mov [game_over], 1
    ret

check_collisions:
    ; Paddle collision
    mov ax, [ball_y]
    cmp ax, 178
    jl no_paddle
    mov ax, [ball_x]
    mov bx, [paddle_x]
    sub bx, 30
    cmp ax, bx
    jl no_paddle
    add bx, 60
    cmp ax, bx
    jg no_paddle

    ; Hit paddle - reverse dy and adjust dx based on position
    neg word ptr [ball_dy]
    sub ax, [paddle_x]
    mov bx, 6
    cwd
    idiv bx             ; DX = -5 to +5
    mov [ball_dx], dx
    call beep

no_paddle:
    ; Brick collision
    mov bx, 0
    mov dx, 30
    mov si, 0
brick_check_row:
    mov di, 20
    mov cx, 0
brick_check_col:
    cmp bricks[bx], 0
    je next_brick
    ; Check if ball inside brick
    mov ax, [ball_x]
    cmp ax, di
    jl next_brick
    add ax, 5
    cmp ax, di
    jle hit_brick
    sub ax, 5
    mov ax, [ball_y]
    cmp ax, dx
    jl next_brick
    add ax, 5
    cmp ax, dx
    jle hit_brick
    jmp next_brick

hit_brick:
    mov bricks[bx], 0
    add [score], 10
    neg word ptr [ball_dy]
    call beep
    call draw_bricks
    call draw_hud

    ; Check win
    mov cx, brick_rows*brick_cols
    mov si, 0
win_check:
    cmp bricks[si], 1
    jne no_win
    inc si
    loop win_check
    mov [game_over], 1
no_win:

next_brick:
    add di, brick_width + 2
    inc cx
    inc bx
    cmp cx, brick_cols
    jl brick_check_col
    add dx, brick_height + 2
    inc si
    cmp si, brick_rows
    jl brick_check_row
    ret

beep:
    mov ax, 1000
    call sound
    mov ax, 800
    call sound
    ret

sound:
    mov bx, ax
    in al, 61h
    or al, 3
    out 61h, al
    mov cx, 3
delay_beep:
    loop $
    mov ax, bx
    mov dx, 12
    mul dx
    mov cx, ax
    loop $
    in al, 61h
    and al, 0FCh
    out 61h, al
    ret

delay_short:
    mov cx, 3000
ds1: loop ds1
    ret

; ===================================
; Interrupt Handlers
; ===================================
key_handler proc
    push ax
    in al, 60h          ; Read scan code

    cmp al, 4Bh         ; Left arrow
    je left_press
    cmp al, 4Dh         ; Right arrow
    je right_press
    cmp al, 39h         ; Space - launch ball
    je space_press
    jmp key_end

left_press:
    cmp [paddle_x], 30
    jle key_end
    sub [paddle_x], 8
    jmp update_paddle

right_press:
    cmp [paddle_x], 290
    jge key_end
    add [paddle_x], 8
    jmp update_paddle

space_press:
    cmp [ball_active], 0
    jne key_end
    mov [ball_active], 1
    jmp key_end

update_paddle:
    call draw_paddle    ; Redraw at new position
    cmp [ball_active], 0
    jne key_end
    mov ax, [paddle_x]
    mov [ball_x], ax    ; Ball follows paddle when not active

key_end:
    mov al, 20h
    out 20h, al         ; EOI
    pop ax
    iret
key_handler endp

timer_handler proc
    push ax
    cmp [seconds], 0
    je no_dec
    dec [seconds]
    call draw_hud
no_dec:
    pop ax
    iret
timer_handler endp

restore_interrupts:
    cli
    mov dx, word ptr [old_int9]
    mov ds, word ptr [old_int9+2]
    mov ax, 2509h
    int 21h

    mov dx, word ptr [old_int1c]
    mov ds, word ptr [old_int1c+2]
    mov ax, 251Ch
    int 21h
    sti
    ret

end start
