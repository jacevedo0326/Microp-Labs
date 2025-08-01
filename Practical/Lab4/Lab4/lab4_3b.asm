;
; Lab4.asm
;
; Created: 3/7/2025 1:28:39 PM
; Author : joshua Acevedo
;
;Definitions
.equ SRAM_START_ADDR = 0xF90000
.equ SRAM_ADDRESS_FINAL  = 0XF92200
.equ TABLE_ADDR = 0x2000
;Timer stuff
.equ CLK_PRE = 1024
.equ F_CPU = 2000000
.equ FRAME_PER_RECIP_A_NUM = 3
;Includes
.include "ATxmega128a1udef.inc"
;Data Memory
; Here we set up the table where the data starts at in program memory
.cseg
.org TABLE_ADDR
.db 0b1111, 0b1010

;Code
.cseg
.org 0x0
rjmp MAIN
; Timer overflow vector
.org TCC0_OVF_vect
   rjmp TIMER_OVF_ISR
.org 0x0200
MAIN:
    ; initialize the stack pointer, stack at 0x3FFF
    ldi r16, 0xFF
    sts CPU_SPL, r16
    ldi r16, 0x3F
    sts CPU_SPH, r16

    ;call the inits
    rcall EBI_INIT
    rcall TCC0_INIT
    ;Start the x, y, and Z pointer

   ;X points to the IO start address
   ldi    XL, LOW(SRAM_START_ADDR)
   ldi    XH, HIGH(SRAM_START_ADDR)
   ldi r16, byte3(SRAM_START_ADDR)
   out    CPU_RAMPX, r16
   ;Y points to the SRAM start address
   ldi    YL, LOW(SRAM_ADDRESS_FINAL)
   ldi    YH, HIGH(SRAM_ADDRESS_FINAL)
   ldi r16, byte3(SRAM_ADDRESS_FINAL)
   out    CPU_RAMPY, r16

    ; Our main loop
LOOP:
   ld r16, X
   ldi r16, 0b1010
   st Y, r16
   rjmp LOOP
   ; Initate the EBI
EBI_INIT:
    push r16
    ldi r16, 0b01010011
    sts PORTH_OUTSET, r16
    ldi r16, 0b00000100
    sts PORTH_OUTCLR, r16
    ldi r16, 0b01010111
    sts PORTH_DIRSET, r16
    ldi r16, 0xFF
    sts PORTK_DIRSET, r16
    ldi r16, 0b00000001
    sts EBI_CTRL, r16
    ;Initiate CS0
   ldi r16, 0b00011101 
   sts EBI_CS0_CTRLA, r16
   ldi r16, byte2(SRAM_START_ADDR) 
   sts EBI_CS0_BASEADDR, r16 
   ldi r16, byte3(SRAM_START_ADDR) 
   sts EBI_CS0_BASEADDR+1, r16 
   pop r16
    ret

    ; Here we initiate the timer and overflow interupt
    TCC0_INIT:
    push r16

    ; Initialize timer
    ldi r16, 0
    sts TCC0_CNT, r16
    sts TCC0_CNT+1, r16

    ; Clears the count register
    clr r16
    sts TCC0_CNT, r16
    sts (TCC0_CNT+1), r16

    ; Set period for ~300ms
    ldi r16, low((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A_NUM)
    sts TCC0_PER, r16
    ldi r16, high((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A_NUM)
    sts TCC0_PER+1, r16

    ; Enable timer overflow interrupt
    ldi r16, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r16     ; Clear any pending interrupts
    ldi r16, TC_OVFINTLVL_MED_gc
    sts TCC0_INTCTRLA, r16     ; Enable overflow interrupt

    ; Start timer with prescaler of 1024
    ldi r16, TC_CLKSEL_DIV1024_gc
    sts TCC0_CTRLA, r16

    sei

    pop r16
    ret

;This is what happens when we start the timer
DELAY_MS:
    push r16

    ; Reset timer counter
    clr r16
    sts TCC0_CNT, r16
    sts TCC0_CNT+1, r16

    ; Clear any pending overflow flag
    ldi r16, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r16

    ; Wait for overflow flag
WAIT_OVERFLOW:
    lds r16, TCC0_INTFLAGS
    sbrs r16, TC0_OVFIF_bp    ; Skip next if overflow bit is set
    rjmp WAIT_OVERFLOW

    ; Clear overflow flag
    ldi r16, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r16

    pop r16
    ret
; Timer interrupt service routine
TIMER_OVF_ISR:
    push r17

    ; Clear overflow flag
    ldi r17, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r17

    pop r17
    reti
;DAD PINS
;CS0 = 0
;WE = 1
;RE = 2
;ALE1 = 3
;A0-A7 = 4-11
;D0-D3=12-15