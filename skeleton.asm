; =============================================================
; skeleton.asm  –  Minimal AVR Assembly Skeleton
; Target : ATmega328P  (Arduino Uno, 16 MHz)
; Toolchain: avr-as / avr-ld  (GNU Binutils for AVR)
; =============================================================

; ----- Device constants (normally pulled from a device include) -----
.equ    RAMEND,   0x08FF      ; Top of SRAM (2 KB on ATmega328P)

; ----- I/O Register addresses (use .equ so we can use IN/OUT) -------
.equ    DDRB,     0x04        ; Data Direction Register B
.equ    PORTB,    0x05        ; Port B Data Register
.equ    SREG,     0x3F        ; Status Register

; ====================================================================
;  INTERRUPT VECTOR TABLE
;  Must live at flash address 0x0000.
;  Each slot is one 16-bit instruction word (2 bytes).
;  Unused vectors just jump to a safe handler.
; ====================================================================
.section .vectors, "ax", @progbits
    rjmp    reset_handler       ; 0x000  RESET
    rjmp    default_isr         ; 0x002  INT0
    rjmp    default_isr         ; 0x004  INT1
    ; ... remaining vectors omitted for brevity ...

; ====================================================================
;  TEXT SECTION  (executable code lives here)
; ====================================================================
.section .text

; --------------------------------------------------------------------
; default_isr – catch-all for unhandled interrupts
;               Simply returns from interrupt; add handling as needed.
; --------------------------------------------------------------------
default_isr:
    reti

; --------------------------------------------------------------------
; reset_handler – entry point after RESET
; --------------------------------------------------------------------
reset_handler:

    ; 1. Initialize the Stack Pointer to top of SRAM
    ;    SP is two 8-bit registers: SPH (high byte) and SPL (low byte)
    ldi     r16, hi8(RAMEND)
    out     0x3E, r16           ; SPH = high byte of RAMEND
    ldi     r16, lo8(RAMEND)
    out     0x3D, r16           ; SPL = low byte  of RAMEND

    ; 2. Clear SREG (status/flag register)
    eor     r1, r1              ; r1 = 0  (r1 is the "zero register" by convention)
    out     SREG, r1

    ; 3. (Optional) Clear the BSS / zero-initialize SRAM here
    ;    Not shown – add a loop writing r1 to SRAM if you use .bss variables

    ; 4. Jump into the main program
    rjmp    main

; --------------------------------------------------------------------
; main – your application logic starts here
; --------------------------------------------------------------------
main:
    ; ---- Example: configure PB5 (Arduino pin 13, built-in LED) ----
    ;      Set PB5 as OUTPUT by writing 1 to bit 5 of DDRB
    ldi     r16, (1 << 5)
    out     DDRB, r16           ; DDRB |= (1 << PB5)

main_loop:
    ; -----------------------------------------------------------------
    ;  Put your program logic here.
    ;  This infinite loop keeps the MCU busy rather than falling off
    ;  the end of flash.
    ; -----------------------------------------------------------------
    rjmp    main_loop           ; loop forever

; ====================================================================
;  DATA SECTION  (initialized variables in SRAM)
;  Declare with:  my_var: .byte 0
; ====================================================================
.section .data

; ====================================================================
;  BSS SECTION  (zero-initialized / uninitialized variables in SRAM)
;  Declare with:  my_buf: .skip 16
; ====================================================================
.section .bss

; ====================================================================
;  END OF FILE
; ====================================================================
