;
; Lab1, Section 4
; Name: Edward Devlin
; Class #: 12122
; PI Name: Hadrian Roy
; Description:	Filled in the provided skeleton code. This code filters the 
;				values of an input table then checks and manipulates the
;				values of those table entries. The program then stores the 
;				the new values in an output table. Output table reads "Smile"
;				when decoded using ACII standards.
;
;******************************************************************************
;  File name: lab1_skeleton.asm
;  Author:  Christopher Crary
;  Last Modified By: Damien Bobrek
;  Last Modified On: 10 September 2020
;  Purpose: To filter data stored within a predefined input table based on a
;			set of given conditions and store a subset of filtered values
;			into an output table.
;******************************************************************************
;*********************************INCLUDES*************************************
.include "ATxmega128a1udef.inc"
;******************************END OF INCLUDES*********************************
;*********************************EQUATES**************************************
; potentially useful expressions
.equ NULL = 0
.equ IN_TABLE_START_ADDR = 0xFACE ; (0xFACE << 0) - 1 1111 0101 1001 1100 = 0x1F59C
.equ OUT_TABLE_START_ADDR = 0x3740
.equ ThirtySeven = 3*7 + 37/3 - (3-7)  ; 21 + 12 + 4
;******************************END OF EQUATES**********************************
;***************************MEMORY CONFIGURATION*******************************
; program memory constants (if necessary)
.cseg
.org 0xFACE		; places the start of input table at address 0xFACE
IN_TABLE: 
.db 0xFD, 0b10101100, '#', 0b00101001, 252, '(', 0x21, 37, 045, '@', '&', 0x3E, 0336, 0b11111111, 60
.db NULL
; label used to calculate size of input table
IN_TABLE_END:

; data memory allocation (if necessary)
.dseg
.org OUT_TABLE_START_ADDR
OUT_TABLE:
.byte (IN_TABLE_END - IN_TABLE)
;*************************END OF MEMORY CONFIGURATION**************************
;********************************MAIN PROGRAM**********************************
.cseg
; configure the reset vector 
;	(ignore meaning of "reset vector" for now)
.org 0x0
	rjmp MAIN

; place main program after interrupt vectors 
;	(ignore meaning of "interrupt vectors" for now)
.org 0x100
MAIN:
; point appropriate indices to input/output tables

; need to point to input table at address (0xFACE << 1) 
; need RAMPZ in this case to equal bits 24-17 of (0x00FACE << 1)

ldi ZL, BYTE3(IN_TABLE << 1)	; load ZL with the 3rd byte of the address
out CPU_RAMPZ, ZL				; put the value ZL into RAMPZ
ldi ZL, LOW(IN_TABLE << 1)		; load ZL with low/first byte of the address
ldi ZH, HIGH(IN_TABLE << 1)		; load ZH witht high/second byte of the address

; need to point to output table in data mem at address 0x3740
ldi YL, LOW(OUT_TABLE)			; dont need to shift left because we
ldi YH, HIGH(OUT_TABLE)			; are pointing to data mem this time

; need to clear the registers I will use to manipulate the values in the table
clr r16
clr r17

	
; loop through input table, performing filtering and storing conditions
LOOP:
	; load value from input table into an appropriate register
	elpm r16, Z+

	; determine if the end of table has been reached (perform general check)
	cpi r16, 0

	; if end of table (EOT) has been reached, i.e., the NULL character was 
	; encountered, the program should branch to the relevant label used to
	; terminate the program (i.e., DONE)
	breq DONE

	; if EOT was not encountered, perform the first specified
	; overall conditional check on loaded value (CONDITION_1)
	cpi r16, 0
	brne CHECK_1

CHECK_1:
	; check if the CONDITION_1 is met (bit 7 is set); if not, branch to 
	; FAILED_CHECK_1
	; if bit7 is set, do not jump to FAILED_CHECK_1
	sbrs r16, 7
	rjmp FAILED_CHECK_1

	; since the CONDITION_1 is met, perform the specified operation
	lsr r16 

	; check if CONDITION_2a is met (< 125); if so, do the specified operation 
	;	and then store the relevant value; if not, do not store anything
	cpi r16, 125
	brsh LOOP		; if it's > 125, branch to LOOP aka do not store in out table
	subi r16, 3
	st Y+, r16

	; the program should jump back to the beginning of the relevant loop
	rjmp LOOP

FAILED_CHECK_1:
	; since the CONDITION_1 is NOT met, perform the second specified operation
	LSL r16

	; check if CONDITION_2b is met (>= 84); if so, do the specified operation 
	; and then store the relevant value; if not, don't store anything
	cpi r16, 84		
	brlo LOOP		; if it's < 84, branch to LOOP aka do not store in out table
	ldi r17, 237
	add r16, r17
	st Y+, r16
		
	; the program should jump back to the beginning of the relevant loop
	rjmp LOOP
	
; end of program (infinite loop)
DONE: 
	rjmp DONE
;*****************************END OF MAIN PROGRAM *****************************