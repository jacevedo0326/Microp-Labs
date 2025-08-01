;
; Lab2.asm
;
; Created: 2/16/2025 12:09:37 PM
; Author : Joshua Acevedo
;  Purpose: To allow LED animations to be created with the OOTB uPAD, 
;			OOTB SLB, and OOTB MB.
;
;  NOTE: The use of this file is NOT required! This file is just given
;        as an example for how to potentially write code more effectively.
;******************************************************************************

;*******INCLUDES*************************************

; The inclusion of the following file is REQUIRED for our course, since
; it is intended that you understand concepts regarding how to specify an 
; "include file" to an assembler. 
.include "ATxmega128a1udef.inc"
;*******END OF INCLUDES******************************


;*******MAIN PROGRAM*********************************
.cseg
; upon system reset, jump to main program (instead of executing
; instructions meant for interrupt vectors)
.org 0x0
	rjmp MAIN

; place the main program somewhere after interrupt vectors (ignore for now)
.org 0x100		; >= 0xFD
MAIN:
; initialize the stack pointer, stack at 0x3FFF
	ldi r16, 0xFF
   sts CPU_SPL, r16
   ldi r16, 0x3F
   sts CPU_SPH, r16

; initialize relevant I/O modules (switches and LEDs)
	rcall IO_INIT
  
LOOP:
    ; Read DIP switch values from PORTF
    lds r16, PORTA_IN   ; Read switch values
    sts PORTC_OUT, r16  ; Output to LEDs
    rjmp LOOP



DONE: 
	rjmp DONE
;*******END OF MAIN PROGRAM *************************

;*******SUBROUTINES**********************************

;****************************************************
; Name: IO_INIT 
; Purpose: To initialize the relevant input/output modules, as pertains to the
;		   application.
; Input(s): N/A ??
; Output: N/A ??
;****************************************************
	
	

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
    ret
