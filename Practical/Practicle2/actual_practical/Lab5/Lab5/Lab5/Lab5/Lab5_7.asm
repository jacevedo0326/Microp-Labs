;
; Lab5.asm
;
; Created: 3/14/2025 3:39:13 PM
; Author : Joshua Acevedo
;


;***Definitions***
.equ TABLE_ADDR = 0x2000
.equ NULL = 0
;USAR Defs
.equ CR = 13 ; Carrige resturn. Could also use '/r'
.equ LF = 10 ; Line feed. Could also use '/n'
.equ BS = 0x08 ; Backspace
.equ StringLength = 100  ; Increased buffer size

;Timer stuff
.equ CLK_PRE = 1024
.equ FRAME_PER_A = 0.07 ;77 MS
.equ FRAME_PER_RECIP_A_NUM =  1000
.equ FRAME_PER_RECIP_A_DEN =  76 ;This is closer to the 77ms period we asked for
.equ F_CPU = 2000000

;***Includes***
.include "ATxmega128a1udef.inc"
;***Memory***
.dseg
.org TABLE_ADDR ; Where test data will be placed

STRING:
     .BYTE StringLength


; Interrupts--------------
.cseg
; USARTD0 Receive Interrupt vector
.org USARTD0_RXC_vect
    rjmp USART_ISR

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
rcall TCC0_INIT
rcall IO_INIT

; Initialize string pointer
    ldi YL, LOW(STRING)
    ldi YH, HIGH(STRING)
    ldi r16, byte3(STRING)
    out CPU_RAMPY, r16

; Main loop - just keeps running while interrupts do the work
LOOP:
    ; Check clock
    lds r17, TCC0_INTFLAGS ; loads the interrupt flag into r17
    sbrs r17, TC0_OVFIF_bp ; Checks the bit which tells us about overflow and skips if it is set
    rjmp LOOP
    ; Off pin
    ldi r16, (0x01 << 6)
    sts PORTD_OUTSET, r16
    ;Clear overflow
    ldi r17, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r17
    
ON_STAGE:
    ; Check clock
    lds r17, TCC0_INTFLAGS ; loads the interrupt flag into r17
    sbrs r17, TC0_OVFIF_bp ; Checks the bit which tells us about overflow and skips if it is set
    rjmp ON_STAGE
    ; On pin
    ldi r16, (0x01 << 6)
    sts PORTD_OUTCLR, r16
    ; Clear overflow
    ldi r17, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r17
    ; Go back
    rjmp LOOP
    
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
    ; Enable USART Interrupts
	; Enable RX Complete Interrupt (medium level)
    ldi r16, USART_RXCINTLVL_MED_gc
    sts USARTD0_CTRLA, r16
	; Enable medium level interrupts in PMIC
	ldi r16, PMIC_MEDLVLEN_bm
	sts PMIC_CTRL, r16

	sei

    pop r16
    ret

USART_ISR:
	; Read the received character
    lds r16, USARTD0_DATA
	; Echos back the recieved character
	sts USARTD0_DATA, r16
	reti

;------------------------------------------------------------------
; TCC0_INIT - Initialize Timer/Counter C0
;------------------------------------------------------------------
TCC0_INIT:
    ; Protect the necessary registers
    push r16

    clr r16
    ; Clears the count register
    sts TCC0_CNT, r16
    sts (TCC0_CNT+1), r16

    ; Set TCC0 period register 
    ldi r16, low((F_CPU / CLK_PRE) / (FRAME_PER_RECIP_A_NUM/FRAME_PER_RECIP_A_DEN))
    sts TCC0_PER, r16
    ldi r16, high((F_CPU / CLK_PRE) / (FRAME_PER_RECIP_A_NUM/FRAME_PER_RECIP_A_DEN))
    sts (TCC0_PER + 1), r16
    
    ; Start timer with prescaler of 1024
    ldi r16, TC_CLKSEL_DIV1024_gc
    sts TCC0_CTRLA, r16
    
    ; Recover the necessary registers
    pop r16

    ; Return
    ret

;------------------------------------------------------------------
; IO_INIT - Initialize I/O pins
;------------------------------------------------------------------   
IO_INIT:
    push r16

    ; Set both pin 0 and pin 6 as output (using bitwise OR)
    ldi r16, (1<<0)|(1<<6)
    sts PORTD_DIRSET, r16
    
    ; Initialize outputs high
    sts PORTD_OUTSET, r16

    pop r16
    ret


