/*
 * Practice3.asm
 *
 *  Created: 2/19/2025 11:52:48 AM
 *   Author: Joshua
 */ 
 ;*******************Includes*************
.include atxmega128a1udef.inc
 ;*******************End of Includes*************
 ;*******************DEFINES*************
 .equ SCF = 2000000
 .equ PRE = 1024
 .equ TIME_PER = 1/27
 .equ TIME_PER_REC = 27



.cseg
.org 0x0
rjmp main

.org 0x100

MAIN:
	rcall TCC0



TCC0:
	push r16 ; Save register always do this

	;Clear counter
    clr r16
    sts TCC0_CNT, r16
    sts (TCC0_CNT+1), r16 ;Clears both bytes in the counter

	; Math to figure out period
	ldi r16, LOW((SCF / PRE) / TIME_PER_REC)
	sts TCC0_PER, r16
	ldi r16, HIGH((SCF / PRE) / TIME_PER_REC)
	sts (TCC0_PER + 1), r16
	
	; Prescaler stuff ??????????????
	ldi r16, TC_CLKSEL_DIV1024_gc
	sts TCC0_CTRLA, r16

	; restore register

	pop r16
	ret


