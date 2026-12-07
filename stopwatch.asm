; =====================================================================
; NASM STOPWATCH - CS310 Final Project
; Authors: ____________ and ____________
; Menu-driven stopwatch for x86-64 Linux (NASM). Type 1-6 + Enter to
; Start, Pause, Resume, Lap, Stop or Exit. The clock is read only when
; a command is entered (no live display).
; TIME: clock_gettime gives [seconds][nanoseconds]; only seconds are
;   used, so results can be ~1 s off. CLOCK_MONOTONIC (never jumps)
;   measures durations. CLOCK_REALTIME (seconds since 1970, UTC) shows
;   the start time; mod 86400 = UTC time of day, NOT local time.
;   elapsed = accum + (now - run_start) if running, else accum.
; PAUSE banks elapsed into accum; RESUME only resets run_start, so
;   paused time never counts. LAP = elapsed - lap_mark, then
;   lap_mark = elapsed (individual laps, not running totals).
; SYSCALLS: number in rax, args in rdi, rsi, rdx, then "syscall";
;   result in rax. syscall overwrites rcx and r11.
; =====================================================================
default rel                       ; [label] operands use RIP-relative addressing

; ---------- Constants: Linux syscall numbers, clock IDs, limits ----------
SYS_READ          equ 0           ; read(fd, buffer, count)
SYS_WRITE         equ 1           ; write(fd, buffer, count)
SYS_EXIT          equ 60          ; exit(status)
SYS_CLOCK_GETTIME equ 228         ; clock_gettime(clock_id, timespec*)
CLOCK_REALTIME    equ 0           ; wall-clock time (UTC)
CLOCK_MONOTONIC   equ 1           ; steady clock for measuring durations
MAX_LAPS          equ 5           ; size of the laps array

; ---------- Initialized data: strings, each ending in a 0 byte ----------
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
lap_label    db "Lap 0: ", 0      ; offset 4 becomes the lap number
time_buf     db "00:00:00", 10, 0 ; digits are overwritten by print_hms

; ---------- Uninitialized data: stopwatch variables (start as 0) ----------
section .bss
state        resb 1               ; 0 = stopped, 1 = running, 2 = paused
timespec     resq 2               ; clock_gettime output: [seconds][nanoseconds]
run_start    resq 1               ; monotonic seconds at last Start/Resume
accum        resq 1               ; active seconds banked before last Resume
lap_mark     resq 1               ; elapsed total at the previous lap
lap_count    resq 1               ; number of laps recorded so far
laps         resq MAX_LAPS        ; lap durations, 8 bytes each
input_buf    resb 16              ; keyboard input line

section .text
global _start

; ---------- Main loop: show menu, read command, jump to handler ----------
_start:
main_loop:
    lea rsi, [menu]               ; rsi = address of the menu string
    call print_str                ; print menu and prompt
    mov rax, SYS_READ             ; syscall: read
    mov rdi, 0                    ; fd 0 = keyboard (stdin)
    lea rsi, [input_buf]          ; where to store the typed bytes
    mov rdx, 16                   ; read at most 16 bytes
    syscall                       ; waits until Enter; rax = bytes read
    cmp rax, 0                    ; 0 = end of input (Ctrl+D), <0 = error
    jle do_exit                   ; either way, quit safely
    mov al, [input_buf]           ; al = first character typed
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
    je do_exit                    ; anything else falls into reject
reject:
    lea rsi, [msg_reject]         ; "Invalid or not allowed right now."
show_msg:
    call print_str                ; print the message in rsi
    jmp main_loop                 ; back to the menu

; ---------- START: only when stopped. Reset, show start time, begin ----------
do_start:
    cmp byte [state], 0           ; must be stopped
    jne reject
    mov qword [accum], 0          ; new session: no banked time
    mov qword [lap_mark], 0       ; first lap is measured from 0
    mov qword [lap_count], 0      ; forget old laps
    lea rsi, [msg_started]
    call print_str
    mov rdi, CLOCK_REALTIME       ; wall-clock time for display
    call get_time                 ; rax = seconds since 1970 (UTC)
    mov rdx, 0                    ; div uses rdx:rax, so clear rdx
    mov rbx, 86400                ; seconds per day
    div rbx                       ; rdx = seconds since UTC midnight
    mov rax, rdx
    call print_hms                ; print HH:MM:SS
begin_running:                    ; shared by START and RESUME
    mov rdi, CLOCK_MONOTONIC
    call get_time                 ; rax = monotonic seconds now
    mov [run_start], rax          ; timing (re)starts here
    mov byte [state], 1           ; state = running
    jmp main_loop

; ---------- RESUME: only when paused. Start timing again, keep accum ----------
do_resume:
    cmp byte [state], 2           ; must be paused
    jne reject
    lea rsi, [msg_resumed]
    call print_str
    jmp begin_running             ; same as START but without the reset

; ---------- PAUSE: only when running. Bank elapsed time into accum ----------
do_pause:
    cmp byte [state], 1           ; must be running
    jne reject
    lea rsi, [msg_paused]
    call print_str
    call get_elapsed              ; rax = active seconds so far
    mov [accum], rax              ; save them
    mov byte [state], 2           ; state = paused
    call print_hms                ; print the elapsed time
    jmp main_loop

; ---------- LAP: only when running and fewer than 5 laps stored ----------
do_lap:
    cmp byte [state], 1           ; must be running
    jne reject
    cmp qword [lap_count], MAX_LAPS
    jae lap_full                  ; array full: never write past it
    call get_elapsed              ; rax = total elapsed now
    mov rbx, rax                  ; keep a copy of the total
    sub rax, [lap_mark]           ; lap = total - total at last lap
    mov [lap_mark], rbx           ; next lap is measured from here
    mov r12, [lap_count]          ; r12 = index of this lap (0-4)
    lea rdi, [laps]               ; rdi = address of the laps array
    mov [rdi + r12*8], rax        ; laps[index] = lap (8 bytes each)
    inc qword [lap_count]
    call print_lap                ; print "Lap N: HH:MM:SS"
    jmp main_loop

lap_full:
    lea rsi, [msg_full]           ; "Lap limit reached (max 5)."
    jmp show_msg

; ---------- STOP: when running or paused. Print total, then all laps ----------
do_stop:
    cmp byte [state], 0           ; cannot stop if already stopped
    je reject
    lea rsi, [msg_stopped]
    call print_str
    call get_elapsed              ; rax = final active time
    mov byte [state], 0           ; state = stopped
    call print_hms                ; print the total
    cmp qword [lap_count], 0      ; any laps to list?
    je main_loop
    lea rsi, [msg_laps]           ; "Lap Times:"
    call print_str
    mov r12, 0                    ; r12 = lap index (syscall keeps r12)
stop_lap_loop:
    call print_lap                ; print lap number r12
    inc r12
    cmp r12, [lap_count]
    jb stop_lap_loop              ; loop while index < lap_count
    jmp main_loop

; ---------- EXIT: end the program with status 0 ----------
do_exit:
    mov rax, SYS_EXIT
    mov rdi, 0                    ; exit status 0 = success
    syscall

; ---------- get_time: in rdi = clock ID, out rax = whole seconds ----------
get_time:
    mov rax, SYS_CLOCK_GETTIME
    lea rsi, [timespec]           ; kernel writes the time here
    syscall
    mov rax, [timespec]           ; keep seconds, ignore nanoseconds
    ret

; ---------- get_elapsed: out rax = active seconds (excludes pauses) ----------
get_elapsed:
    mov rax, [accum]              ; paused/stopped: elapsed = accum
    cmp byte [state], 1
    jne get_elapsed_done
    mov rdi, CLOCK_MONOTONIC      ; running: add the current stretch
    call get_time                 ; rax = now
    sub rax, [run_start]          ; rax = now - run_start
    add rax, [accum]              ; rax = accum + (now - run_start)
get_elapsed_done:
    ret

; ---------- print_lap: in r12 = lap index, prints "Lap N: HH:MM:SS" ----------
print_lap:
    mov rax, r12
    add al, '1'                   ; index 0 -> character '1'
    mov [lap_label + 4], al       ; patch the digit in "Lap 0: "
    lea rsi, [lap_label]
    call print_str
    lea rdi, [laps]               ; rdi = address of the laps array
    mov rax, [rdi + r12*8]        ; rax = laps[index]
    call print_hms
    ret

; ---------- print_hms: in rax = seconds, prints "HH:MM:SS" + newline ----------
print_hms:
    mov rdx, 0                    ; clear rdx before div
    mov rbx, 3600
    div rbx                       ; rax = hours, rdx = leftover seconds
    push rdx                      ; save leftover (put_two_digits uses rdx)
    lea rdi, [time_buf]           ; hours go at time_buf[0..1]
    call put_two_digits
    pop rax                       ; rax = leftover seconds
    mov rdx, 0
    mov rbx, 60
    div rbx                       ; rax = minutes, rdx = seconds
    push rdx                      ; save seconds
    lea rdi, [time_buf + 3]       ; minutes go at time_buf[3..4]
    call put_two_digits
    pop rax                       ; rax = seconds
    lea rdi, [time_buf + 6]       ; seconds go at time_buf[6..7]
    call put_two_digits
    lea rsi, [time_buf]
    call print_str
    ret

; ---------- put_two_digits: in rax = 0-99, rdi = destination address ----------
put_two_digits:
    mov rdx, 0
    mov rbx, 10
    div rbx                       ; rax = tens digit, rdx = ones digit
    add al, '0'                   ; number -> ASCII character
    mov [rdi], al
    add dl, '0'
    mov [rdi + 1], dl
    ret

; ---------- print_str: in rsi = address of a 0-terminated string ----------
print_str:
    mov rdx, 0                    ; rdx = length counter
count_loop:
    cmp byte [rsi + rdx], 0       ; reached the 0 byte?
    je write_it
    inc rdx
    jmp count_loop
write_it:
    mov rax, SYS_WRITE            ; syscall: write(1, rsi, rdx)
    mov rdi, 1                    ; fd 1 = screen (stdout)
    syscall
    ret
