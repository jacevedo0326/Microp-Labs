;
; Practice2.asm
;
; Created: 2/19/2025 10:57:56 AM
; Author : Joshua
;


; Replace with your application code
ROUTINE_A:
	; Initialize Pin 0 as input
	ldi r16, 0x01
	sts PORTE_DIRCLR, r16
	; Initialize Pin 7 as output
	ldi r16, (0x01 << 7)
	sts PORTE_DIRSET, r16

ROUTINE_B:
	lds r16, PORTE_DIR; Loads the direction regiseter of PORTE into r16
	ldi r17, (0x01 << 7); Set a 1 in bit 7 for the toggle command

	sbrc r16, 0 ; If pin 0 is clear skip next line
	sts PORTE_OUTTGL, r17 ;Here we toggle the pin

	rjmp ROUTINE_B

