SYS_READ          equ 0
SYS_WRITE         equ 1
SYS_EXIT          equ 60
SYS_CLOCK_GETTIME equ 228
CLOCK_REALTIME    equ 0
CLOCK_MONOTONIC   equ 1
MAX_LAPS          equ 5

section .data
menu         db 10, "======== NASM STOPWATCH ========", 10
             db "1. Start   2. Pause   3. Resume", 10
             db "4. Lap     5. Stop    6. Exit", 10, "Enter command: ", 0
msg_started  db "Stopwatch started at (UTC) ", 0
msg_paused   db "Stopwatch paused.", 10, "Elapsed time: ", 0
msg_resumed  db "Stopwatch resumed.", 10, 0
msg_stopped  db "Stopwatch stopped.", 10, "Total elapsed time: ", 0
msg_laps     db 10, "Lap Times:", 10, 0
msg_full     db "Lap limit reached (max 5).", 10, 0
msg_reject   db "Invalid or not allowed right now.", 10, 0
lap_label    db "Lap 0: ", 0
time_buf     db "00:00:00", 10, 0

section .bss
state        resb 1
timespec     resq 2
run_start    resq 1
accum        resq 1
lap_mark     resq 1
lap_count    resq 1
laps         resq MAX_LAPS
input_buf    resb 16

section .text
global _start

_start:
main_loop:
    mov rsi, menu
    call print_str
    mov rax, SYS_READ
    mov rdi, 0
    mov rsi, input_buf
    mov rdx, 16
    syscall
    cmp rax, 0
    jle do_exit
    mov al, [input_buf]
    cmp al, '1'
    je do_start
    cmp al, '2'
    je do_pause
    cmp al, '3'
    je do_resume
    cmp al, '4'
    je do_lap
    cmp al, '5'
    je do_stop
    cmp al, '6'
    je do_exit
reject:
    mov rsi, msg_reject
show_msg:
    call print_str
    jmp main_loop

do_start:
    cmp byte [state], 0
    jne reject
    mov qword [accum], 0
    mov qword [lap_mark], 0
    mov qword [lap_count], 0
    mov rsi, msg_started
    call print_str
    mov rdi, CLOCK_REALTIME
    call get_time
    mov rdx, 0
    mov rbx, 86400
    div rbx
    mov rax, rdx
    call print_hms
begin_running:
    mov rdi, CLOCK_MONOTONIC
    call get_time
    mov [run_start], rax
    mov byte [state], 1
    jmp main_loop

do_resume:
    cmp byte [state], 2
    jne reject
    mov rsi, msg_resumed
    call print_str
    jmp begin_running

do_pause:
    cmp byte [state], 1
    jne reject
    mov rsi, msg_paused
    call print_str
    call get_elapsed
    mov [accum], rax
    mov byte [state], 2
    call print_hms
    jmp main_loop

do_lap:
    cmp byte [state], 1
    jne reject
    cmp qword [lap_count], MAX_LAPS
    jae lap_full
    call get_elapsed
    mov rbx, rax
    sub rax, [lap_mark]
    mov [lap_mark], rbx
    mov r12, [lap_count]
    mov [laps + r12*8], rax
    inc qword [lap_count]
    call print_lap
    jmp main_loop

lap_full:
    mov rsi, msg_full
    jmp show_msg

do_stop:
    cmp byte [state], 0
    je reject
    mov rsi, msg_stopped
    call print_str
    call get_elapsed
    mov byte [state], 0
    call print_hms
    cmp qword [lap_count], 0
    je main_loop
    mov rsi, msg_laps
    call print_str
    mov r12, 0
stop_lap_loop:
    call print_lap
    inc r12
    cmp r12, [lap_count]
    jb stop_lap_loop
    jmp main_loop

do_exit:
    mov rax, SYS_EXIT
    mov rdi, 0
    syscall

get_time:
    mov rax, SYS_CLOCK_GETTIME
    mov rsi, timespec
    syscall
    mov rax, [timespec]
    ret

get_elapsed:
    mov rax, [accum]
    cmp byte [state], 1
    jne get_elapsed_done
    mov rdi, CLOCK_MONOTONIC
    call get_time
    sub rax, [run_start]
    add rax, [accum]
get_elapsed_done:
    ret

print_lap:
    mov rax, r12
    add al, '1'
    mov [lap_label + 4], al
    mov rsi, lap_label
    call print_str
    mov rax, [laps + r12*8]
    call print_hms
    ret

print_hms:
    mov rdx, 0
    mov rbx, 3600
    div rbx
    push rdx
    mov rdi, time_buf
    call put_two_digits
    pop rax
    mov rdx, 0
    mov rbx, 60
    div rbx
    push rdx
    mov rdi, time_buf + 3
    call put_two_digits
    pop rax
    mov rdi, time_buf + 6
    call put_two_digits
    mov rsi, time_buf
    call print_str
    ret

put_two_digits:
    mov rdx, 0
    mov rbx, 10
    div rbx
    add al, '0'
    mov [rdi], al
    add dl, '0'
    mov [rdi + 1], dl
    ret

print_str:
    mov rdx, 0
count_loop:
    cmp byte [rsi + rdx], 0
    je write_it
    inc rdx
    jmp count_loop
write_it:
    mov rax, SYS_WRITE
    mov rdi, 1
    syscall
    ret

; ======================= DOCUMENTATION =======================
; PURPOSE: menu stopwatch (type 1-6 + Enter). The clock is read
;   only when a command arrives, so there is no live display.
; VARIABLES: state 0=stopped 1=running 2=paused. timespec gets
;   [seconds][nanoseconds] from clock_gettime. run_start = clock
;   at last Start/Resume. accum = active seconds banked before
;   last Resume. lap_mark = elapsed at previous lap. laps holds
;   5 lap durations (8 bytes each). Strings end in a 0 byte.
; LABELS: main_loop prints the menu, reads a line and jumps on
;   its 1st character; read <= 0 (Ctrl+D) exits. Each do_* checks
;   state first and jumps to reject if the command is not allowed.
;   do_start resets accum/laps, prints the start time, then falls
;   into begin_running (run_start = now, state = 1). do_resume
;   reuses begin_running WITHOUT the reset. Helpers: get_time
;   (rdi clock id -> rax seconds), get_elapsed, print_hms (rax ->
;   HH:MM:SS), put_two_digits (rax 0-99 -> [rdi]), print_lap,
;   print_str (writes [rsi] up to its 0 byte).
; SYSCALLS: number in rax, args in rdi, rsi, rdx, then syscall.
;   read=0 (fd 0 keyboard), write=1 (fd 1 screen), exit=60,
;   clock_gettime=228. syscall wipes rcx/r11, so laps use r12.
; TIME: elapsed = accum + (now - run_start) if running, else
;   accum. MONOTONIC never jumps, so durations use it. REALTIME
;   = seconds since 1970 UTC; mod 86400 = UTC time of day (not
;   local time). Whole seconds only, so results can be ~1 s off.
; PAUSE banks elapsed into accum; RESUME only resets run_start.
; LAP = elapsed - lap_mark, then lap_mark = elapsed (individual
;   laps, pauses excluded; time after the last lap still counts).
; DIV: rdx:rax / operand -> rax quotient, rdx remainder (rdx=0).
