; MEMF.COM - print the largest free block (INT 21h AH=48h) and the memory top (INT 12h) in KB
        bits 16
        cpu 8086
        org 100h
        mov bx, [2]             ; PSP: the segment after the memory given to this program
        mov ax, cs
        sub bx, ax
        mov cl, 6
        shr bx, cl
        mov ax, bx
        call num
        mov dx, m1
        mov ah, 9
        int 21h
        int 12h
        call num
        mov dx, m2
        mov ah, 9
        int 21h
        ret
num:    mov di, buf + 5
        mov bx, 10
.l:     xor dx, dx
        div bx
        add dl, '0'
        dec di
        mov [di], dl
        or ax, ax
        jnz .l
        mov dx, di
        mov ah, 9
        int 21h
        ret
m1:     db ' KB largest free block', 13, 10, '$'
m2:     db ' KB (INT 12h)', 13, 10, '$'
buf:    db '     $'
