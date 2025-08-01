;
; Lab4.asm
;
; Created: 3/7/2025 1:28:39 PM
; Author : joshua Acevedo
;
;***Includes***
.include "ATxmega128a1udef.inc"
;***Definitions***
.equ SRAM_START_ADDR = 0xF90000
.equ IO_START_ADDR1  = 0x6000
.equ IO_START_ADDR2  = 0x8000
;Timer stuff
.equ CLK_PRE = 1024
.equ F_CPU = 2000000
.equ FRAME_PER_RECIP_A_NUM = 5
;***Data Memory***
;***Code***
.cseg 
.org 0x0
rjmp MAIN
.org 0x100
MAIN:
	; initialize the stack pointer, stack at 0x3FFF
    ldi r16, 0xFF
    sts CPU_SPL, r16
    ldi r16, 0x3F
    sts CPU_SPH, r16

	rcall EBI_INIT
	rcall IO_INIT
	;Start the x and y pointer
	ldi	XL, LOW(IO_START_ADDR1)
	ldi	XH, HIGH(IO_START_ADDR1)
	ldi r16, byte3(IO_START_ADDR1)
	out	CPU_RAMPX, r16
	;Read from switches
	LOOP:
	ld r16, X;Here goes whichever port for the input
	sts PORTC_OUT, r16
	rjmp LOOP


IO_INIT:
; protect relevant registers
    push r16    ; Add this to properly protect r16
    
    ldi r16, 0xFF
    sts PORTC_OUT, r16  ; Set LEDs initially off (all 1s)
    sts PORTC_DIR, r16  ; Set PORTC as outputs for LEDs



    ldi r16, 0x00
    sts PORTA_DIR, r16  ; Set PORTF as inputs for DIP switches
    
; recover relevant registers
    pop r16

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

	;CS2
	ldi r16, 0b00010101 
	sts EBI_CS2_CTRLA, r16 
	ldi r16, byte2(IO_START_ADDR1) 
	sts EBI_CS2_BASEADDR, r16 
	ldi r16, byte3(IO_START_ADDR1) 
	sts EBI_CS2_BASEADDR+1, r16 
	pop r16
	ret

	;CS3
	ldi r16, 0b00010101 
	sts EBI_CS3_CTRLA, r16 
	ldi r16, byte2(IO_START_ADDR2) 
	sts EBI_CS3_BASEADDR, r16 
	ldi r16, byte3(IO_START_ADDR2) 
	sts EBI_CS3_BASEADDR+1, r16 
	pop r16
	ret