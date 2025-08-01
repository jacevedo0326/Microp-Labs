;******************************************************************************
;  File name: lab1_skeleton.asm
;  Author:  Christopher Crary
;  Last Modified By: Dr. Schwartz
;  Last Modified On: 17 Jan 2022
;  Purpose: To filter data stored within a predefined input table based on a
;		set of given conditions and store a subset of filtered values
;		into an output table.
;***********INCLUDES*************************************
.include "ATxmega128a1udef.inc"
;***********END OF INCLUDES******************************
;***********EQUATES**************************************
; potentially useful expressions
.equ NULL = 0
.equ ThirtySeven = 3*7 + 37/3 - (3-7)  ; 21 + 12 + 4
.equ CONDITION_1 = 7
.equ CONDITION_1a = 122
.equ CONDITION_2 = 170
;***********END OF EQUATES*******************************
;***********MEMORY CONFIGURATION*************************
; program memory constants (if necessary)
.cseg
.org 0xFA37
IN_TABLE:
.db 0b11111111, 'W', 42, 0x64, 0b00011100, '<', 0xF2, 232, '&', '#', 0xFE, 0b11101110, 37, 0360
.db NULL
; label below is used to calculate size of input table
IN_TABLE_END:

; data memory allocation (if necessary)
.dseg
; initialize the output table starting address
.org 0x3701
OUT_TABLE:
.byte (IN_TABLE_END - IN_TABLE)
;***********END OF MEMORY CONFIGURATION***************
;***********MAIN PROGRAM*******************************
.cseg
; configure the reset vector 
;	(ignore meaning of "reset vector" for now)
.org 0x0
	rjmp MAIN

; place main program after interrupt vectors 
;	(ignore meaning of "interrupt vectors" for now)
.org 0x100
MAIN:
	ldi ZL, byte3(IN_TABLE << 1)
	out CPU_RAMPZ, ZL 

	ldi ZL, low(IN_TABLE << 1)
	ldi ZH, high(IN_TABLE << 1) ;point appropriate indices to input/output tables (is RAMP needed?)

	ldi YL, low(OUT_TABLE)
	ldi YH, high(OUT_TABLE)
	
; loop through input table, performing filtering and storing conditions
LOOP:
	elpm r16, Z+ ; load value from input table into an appropriate register
		         ; lpm if no cpu rampz
	ldi r17, NULL
	cp r16, r17 ; determine if the end of table has been reached (perform general check)
	breq DONE ; if end of table (EOT) has been reached, i.e., the NULL character was 
			  ; encountered, the program should branch to the relevant label used to
			  ; terminate the program (e.g., DONE)
	
	; if EOT was not encountered, perform the first specified 
	; overall conditional check on loaded value (CONDITION_1)
CHECK_1:
	sbrs r16, CONDITION_1 ; check if the CONDITION_1 is met (bit 7 of # is set); 
	rjmp FAILED_CHECK_1 ;   if not, branch to FAILED_CHECK1

	lsr r16 ; since the CONDITION_1 is met, perform the specified operation
	        ;   (divide # by 2)
	
	clr r17
	ldi r17, CONDITION_1a
	cp r16, r17 ; check if CONDITION_1a is met (result < 122); if so, then subtract 5 and store 
	brlo SUB1;    the relevant value; if not, do not store anything
	
	; the program should jump back to the beginning of the relevant loop
	rjmp LOOP
	

FAILED_CHECK_1:
	lsl r16 ; since the CONDITION_1 is NOT met, perform the second specified
	        ;    operation (multiply by 2)
	
	clr r17
	ldi r17, CONDITION_2
	cp r16, r17 ; check if CONDITION_2 is met (result >= 170); if so, then do the specified 
	brsh SUB2;    operation (subtract 103) and then store it; if not, don't store it
	
	; the program should jump back to the beginning of the relevant loop
	rjmp LOOP

SUB1:
	clr r17
	ldi r17, 5 ; load 5 into r17
	sub r16, r17
	st Y+, r16
	rjmp LOOP ; the program should jump back to the beginning of the relevant loop

SUB2:
	clr r17
	ldi r17, 103 ; load 103 into r17
	sub r16, r17
	st Y+, r16
	rjmp LOOP ; the program should jump back to the beginning of the relevant loop	

; end of program (infinite loop)
DONE: 
	rjmp DONE
;***********END OF MAIN PROGRAM **********************