;
; practice_1_2.asm
;
; Created: 2/11/2025 10:20:01 PM
; Author : Joshua Acevedo
;

;*********************************INCLUDES***********************************
.include "ATxmega128a1udef.inc"

;***************************END OF INCLUDES*********************************
;***************************Main Program*********************************
.cseg ;Here we initiate program memory which is only read
.org 0x0 ;Here is our reset vector
rjmp main

.org 0x100 ; Here is where our program will live

MAIN:
	ldi R16,5
	ldi R17,8
	mov R18, R17

LOOP:
	add R19,R16
	subi R18,1; Do it before the compare
	cpi R18,0
	breq DONE
	rjmp LOOP

DONE:
	rjmp DONE

