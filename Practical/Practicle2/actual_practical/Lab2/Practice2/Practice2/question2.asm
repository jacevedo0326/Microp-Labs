/*
 * question2.asm
 *
 *  Created: 2/19/2025 11:20:16 AM
 *   Author: Joshua
 */ 
 ;*******INCLUDES*************************************
.include "ATxmega128a1udef.inc"      ; Include AVR definitions

.cseg
.org 0x0
    rjmp MAIN                        ; Reset vector

.org 0x100                           ; Main program start

MAIN:
	ldi r16, 0b11100010
	sts PORTD_DIR, r16 ; Test value
	lds r16, PORTD_DIR
	andi r16, 0b10001111
	ori r16, 0b00000111
	sts PORTD_DIR, r16
	rjmp DONE

DONE:
rjmp DONE
 