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
.equ BS = 0x08 ; Backspace
.equ StringLength = 100  ; Increased buffer size

;***Includes***
.include "ATxmega128a1udef.inc"
;***Memory***
.dseg
.org TABLE_ADDR ; Where test data will be placed
STRING:
     .BYTE StringLength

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

REPEAT:
; Initialize string pointer
    ldi YL, LOW(STRING)
    ldi YH, HIGH(STRING)
    ldi r16, byte3(STRING)
    out CPU_RAMPY, r16

    rcall IN_STRING
    
; Reset pointer to beginning 
    ldi YL, LOW(STRING)
    ldi YH, HIGH(STRING)
    ldi r16, byte3(STRING)
    out CPU_RAMPY, r16
    
    rcall OUT_STRING
    
; newline after string output
    ldi r16, CR
    rcall OUT_CHAR
    ldi r16, LF
    rcall OUT_CHAR
    
    rjmp REPEAT

/*-------------------------------------------------------------
IN_STRING subroutine:
Reads all the inputs, puts a null charcter when enter is pressed indicating end of string
--------------------------------------------------------------*/
IN_STRING:
    rcall IN_CHAR
    
    ; Check if Enter pressed
    cpi r16, CR
    breq HANDLE_ENTER
    
    ; Check if Backspace pressed
    cpi r16, BS
    breq HANDLE_BACKSPACE
    
    ; Store regular character
    st Y+, r16
    
    ; Continue reading
    rjmp IN_STRING


HANDLE_BACKSPACE:
	ldi r16, 0
	st Y, r16
	ld r16, -y
	rjmp IN_STRING
HANDLE_ENTER:
    ; Add NULL terminator
    ldi r16, NULL
    st Y, r16
    
    ret

/*-------------------------------------------------------------
OUT_STRING subroutine:
Outputs string to putty until find null
--------------------------------------------------------------*/
OUT_STRING:
    push r16
    push r17
    
OUT_LOOP:
    ld r16, Y+
    
    cpi r16, NULL
    breq OUT_DONE
    
    rcall OUT_CHAR
    
    rjmp OUT_LOOP
    
	OUT_DONE:
    pop r17
    pop r16
    ret

/*-------------------------------------------------------------
SEND_CHAR subroutine:
Helper function to send a single character via USART
Takes character to send in r16
--------------------------------------------------------------*/
OUT_CHAR:
    push r17
    
TX_POLL:
    ; Load status register
    lds r17, USARTD0_STATUS
    
    ; Check if data register empty
    sbrs r17, USART_DREIF_bp
    rjmp TX_POLL
    
    ; Send the character
    sts USARTD0_DATA, r16
    
    pop r17
    ret

/*-------------------------------------------------------------
IN_CHAR subroutine:
This is the subroutine that reads characters
Returns character in r16
--------------------------------------------------------------*/
IN_CHAR:
RX_POLL:
    ; Load status register
    lds r16, USARTD0_STATUS
    
    ; Check if receive flag is set
    sbrs r16, USART_RXCIF_bp
    rjmp RX_POLL
    
    ; Read the character into r16
    lds r16, USARTD0_DATA
    ret

/*------------------------------------------------
Initialize the USART pins
-------------------------------------------------*/
INIT_USART_PINS:
    push r16
    ; INIT_USART_PINS
    .equ BIT3 = 1<<3; PORTD0 Tx is in bit 3
    .equ BIT2 = 1<<2; PORTD0 Rx is in bit 2
    
    ; Set the TX line to default to '1' (idle) as described in the documentation
    ; Set PortD_PIN 3 as output for TX pin of USARTD0
    ldi r16, BIT3
    sts PORTD_OUTSET, r16
    sts PORTD_DIRSET, r16
    
    ; Set PORTD_PIN2 as input for RX
    ldi r16, BIT2
    sts PORTD_DIRCLR, r16
    
    pop r16
    ret

/*-----------------------------------------------
Initialize all the usart modes and frequencies and such
------------------------------------------------*/
INIT_USART:
    ; Equate statements so we can easily change the BSel and BScale
    .equ BSel = 13
    .equ BScale = -3
    
    push r16
    ; Set parity to odd, 8 bit frame, 1 stop bit
    ldi r16, USART_PMODE_ODD_gc | USART_CMODE_ASYNCHRONOUS_gc | USART_CHSIZE_8BIT_gc 
    sts USARTD0_CTRLC, r16
    
    ; Initialize the Baud Rate
    ; Set BAUDCTRLA with only the lower 8 bits of BSel
    ldi r16, low(BSel)
    sts USARTD0_BAUDCTRLA, r16
    
    ; Set BAUDCTRLB to BScale | BSel. Lower 4 bits are upper 4 bits
    ldi r16, ((BScale << 4) | high(BSel))
    sts USARTD0_BAUDCTRLB, r16
    
    ; Enable Tx and RX
    ldi r16, (1<<4 | 1<<3)
    sts USARTD0_CTRLB, r16
    
    pop r16
    ret