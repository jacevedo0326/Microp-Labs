;
; practice1_1.asm
;
; Created: 2/11/2025 2:30:33 PM
; Author : Joshua Acevedo
;


;*********************************INCLUDES***********************************
.include "ATxmega128a1udef.inc"

;***************************END OF INCLUDES*********************************
;***************************Memory*********************************
; program memory constants
.cseg ; This tells me I'm writing in program memory
.org	0xD007 ; This is here I'm starting the input table

IN_TAB: ; This is me labeling the input table
	.db 150,1,2,3,4,10,7,7,8,9
; label below is used to calculate the size of the input table
IN_TAB_END:

.dseg ; Here we say we are writing in data memory
.org 0x2A0E

OUT_TAB:
	.byte (IN_TAB_END - IN_TAB)

;***************************END OF MEMORY*********************************
;***************************MAIN PROGRAM*********************************
.cseg
.org 0x0
	rjmp MAIN
.org 0x100

MAIN:
    ; point appropriate indices to input/output tables
    ldi     YH, HIGH(OUT_TAB)
    ldi     YL, LOW(OUT_TAB)
    ldi     ZH, HIGH(IN_TAB << 1)      ; For program memory
    ldi     ZL, LOW(IN_TAB << 1)
    ldi     r18, byte3(IN_TAB << 1)
    sts     CPU_RAMPZ, r18
LOOP:
	elpm R16, Z+ ;Here we are getting from the table and post incrementing
	elpm R17, Z+ ;Here we are getting from the table and post incrementing
	cp R16,R17
	breq DONE
	add R16,R17 ; Here we add the registers together.
	cbr R16, 0x80 ;Just find a number equal to the bit you want to clear
	sbr R16, 1
	st Y+,R16
	
	rjmp loop; Has to be loop not main or else it will be endlress
DONE:
	rjmp DONE