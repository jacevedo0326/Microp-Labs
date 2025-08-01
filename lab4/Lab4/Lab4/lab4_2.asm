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
.equ IO_START_ADDR  = 0x4D2000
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
	;Start the x and y pointer
	ldi	XL, LOW(IO_START_ADDR)
	ldi	XH, HIGH(IO_START_ADDR)
	ldi r16, byte3(IO_START_ADDR)
	out	CPU_RAMPX, r16
	;Read from switches
	LOOP:
	ld r16, X;Here goes whichever port for the input
	st X, r16; Here goes whichever port for the led
	rjmp LOOP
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
	;CS0
	ldi r16, 0b00011101 
	sts EBI_CS0_CTRLA, r16
	ldi r16, byte2(SRAM_START_ADDR) 
	sts EBI_CS0_BASEADDR, r16 
	ldi r16, byte3(SRAM_START_ADDR) 
	sts EBI_CS0_BASEADDR+1, r16 
	;CS2
	ldi r16, 0b00000001 
	sts EBI_CS2_CTRLA, r16 
	ldi r16, byte2(IO_START_ADDR) 
	sts EBI_CS2_BASEADDR, r16 
	ldi r16, byte3(IO_START_ADDR) 
	sts EBI_CS2_BASEADDR+1, r16 
	pop r16
	ret