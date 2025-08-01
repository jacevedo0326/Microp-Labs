;
; Lab5.asm
;
; Created: 3/14/2025 3:39:13 PM
; Author : joshu
;


;***Definitions***
.equ TABLE_ADDR = 0x2000
.equ NULL = 0
;USAR Defs
.equ CR = 13 ; Carrige resturn. Could also use '/r'
.equ LF = 10 ; Line feed. Could also use '/n'
.equ Prompt = '?'
.equ StringLength = 10
.dseg



;***Includes***
.include "ATxmega128a1udef.inc"
;***Memory***
.cseg
.org TABLE_ADDR ; Where test data will be placed
TABLE:
.db 'J', 'o', 's', 'h', 'u', 'a', ' ', 'A', 'c', 'e', 'v', 'e', 'd', 'o', NULL

.org 0x2000 ; Where data will be placed
;***Code***
.cseg
.org 0x0
rjmp MAIN

MAIN:
; Stack pointer
ldi r16, 0xFF
out CPU_SPL, r16
ldi r16, 0x3F
out CPU_SPH, r16

; INITS
rcall INIT_USART_PINS
rcall INIT_USART

; Stack pointer
	ldi	ZL, LOW(TABLE_ADDR << 1)
	ldi	ZH, HIGH(TABLE_ADDR << 1)
	ldi r16, byte3(TABLE_ADDR <<1)
	out	CPU_RAMPZ, r16

LOOP:
; Store the last input value, inc porinter, dec counter
	elpm r16, Z+
	cpi r16, NULL
	breq FINISH
; Output a charcter
	rcall OUT_STRING

;Looop back for next character
	brne LOOP
; Echo character
rcall  OUT_STRING


OUT_STRING:
	push r17

TX_POLL:
; Load status register
	lds r17, USARTD0_STATUS

;Check if the data register empty flag (Derif) is set (to send out charcter
; else go back to polling
	sbrs r17, USART_DREIF_bp
	rjmp TX_POLL

;Send the charcter out over the USART
	sts USARTD0_DATA, r16

	pop r17

	ret

INIT_USART_PINS:
push r16
; INIT_USART_PINS
.equ BIT3 = 1<<3; PORTD0 Tx is in bit 3
.equ BIT2 = 1<<2; PORTD0 Rx is in bit 2

;Set the tTX line to default to '1' (idle) as described in the documentation
;Set PortD_PIN 3 as output for TX pin of USARTD0
ldi r16, BIT3
sts PORTD_OUTSET, r16
sts PORTD_DIRSET, r16

; Set PORTD_PIN2 as input for 
ldi r16, BIT2
sts PORTD_DIRCLR, r16

pop r16
ret

INIT_USART:
; Equate statements so we can easily change teh BSel and BScale
; Change this!!!!!!!!!!!!!!!!!!!!!
	.equ BSel = 13
	.equ BScale = -3

	push r16
;Set parity to none, 8 bit frame, 1 stop bit (0x3)
; CHANGE THIS !!!!!!!!!!!!!!!!
	ldi r16, USART_PMODE_ODD_gc | USART_CMODE_ASYNCHRONOUS_gc | USART_CHSIZE_8BIT_gc 
	sts USARTD0_CTRLC, r16

;Initialize the Baud Rate
; Set BAUDCTRLA with only the lower 8 bits of BSel
	ldi r16, low(BSEL)
	sts USARTD0_BAUDCTRLA, r16
;Set BAUDCTRLB to BScale |BSel. Lower 4 bits are upper 4 bits

ldi r16, (( BSCALE << 4) | high(BSel))
sts USARTD0_BAUDCTRLB, R16

; Enable Tx and RX
	ldi r16, (1<<4 | 1<<3)
	sts USARTD0_CTRLB, r16
	
	pop r16
ret

FINISH:
	;Carrage return and linefeed
	ldi r16, CR
	rcall OUT_STRING
	ldi r16, LF
	rcall OUT_STRING
FINISH_LOOP:
	rjmp FINISH_LOOP