;
; Lab4.asm
;
; Created: 3/7/2025 1:28:39 PM
; Author : joshua Acevedo
;
;***Includes***
.include "ATxmega128a1udef.inc"
;***Definitions***
.equ SRAM_START_ADDR = 0xF90000
.equ IO_START_ADDR1  = 0x6000
.equ IO_START_ADDR2  = 0x8000
;Timer stuff
.equ CLK_PRE = 1024
.equ F_CPU = 2000000
.equ FRAME_PER_RECIP_A_NUM = 12
;***Data Memory***
;***Code***
.cseg
.org 0x0
rjmp MAIN
; Timer overflow vector


.org TCC1_OVF_vect
	rjmp TIMER_OVF_ISR
.org 0x0200
MAIN:
	; initialize the stack pointer, stack at 0x3FFF
    ldi r16, 0xFF
    sts CPU_SPL, r16
    ldi r16, 0x3F
    sts CPU_SPH, r16

	; Call inits
	rcall EBI_INIT
	rcall IO_INIT
	rcall TCC0_INIT
	rcall TCC1_INIT

	;Start the x and y pointer
	ldi	XL, LOW(IO_START_ADDR1)
   ldi	XH, HIGH(IO_START_ADDR1)
   ldi r16, byte3(IO_START_ADDR1)
   out	CPU_RAMPX, r16

	;Read from switches
READ_LOOP:
	

	;If IN[0] = 1, we must toggle LED[0]
	ld r16, X
	sts PORTC_OUT, r16
	sbrs r16, 0 ; If bit 0 is 0 then we skip the next line
	rjmp TOGGLE_LOOP

	;If in[0] = 0, we must keep LED[0] on
	sbrc r16,0
	rjmp LED_CONSTANT_ON
	rjmp READ_LOOP
	
TOGGLE_LOOP:
	ld r16, X
	sbrc r16, 0; If bit 0 is 0 then we skip the next line
	rjmp READ_LOOP
    ; Check clock
   lds r17, TCC0_INTFLAGS ; loads the interupt flag into r17
   sbrs r17, TC0_OVFIF_bp ; Checks the bit which tells us about overflow and skips if it is set
   rjmp TOGGLE_LOOP
   ; Off pin
   ldi r16, 0x01
   sts PORTC_OUTSET, r16
   ldi r16, 0b10000000
   sts PORTC_OUTSET, r16
   ;Clear overflow
   ldi r17, TC0_OVFIF_bm
   sts TCC0_INTFLAGS, r17
ON_STAGE:
   ; Check clock
   lds r17, TCC0_INTFLAGS ; loads the interupt flag into r17
   sbrs r17, TC0_OVFIF_bp ; Checks the bit which tells us about overflow and skips if it is set
   rjmp ON_STAGE
   ;on pin
   ldi r16, 0x01
   sts PORTC_OUTCLR, r16
   ldi r16, 0b10000000
   sts PORTC_OUTCLR, r16
;Clear overflow
   ldi r17, TC0_OVFIF_bm
   sts TCC0_INTFLAGS, r17
   ;go back
   rjmp TOGGLE_LOOP

LED_CONSTANT_ON:
	ld r16, X
	sbrs r16,0
	rjmp READ_LOOP
	ld r16, X
	sts PORTC_OUT, r16
	ldi r16, 1
	sts PORTC_OUTCLR, r16
	rjmp LED_CONSTANT_ON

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

   TCC0_INIT:
   push r16
   
   ; Initialize timer
   ldi r16, 0
   sts TCC0_CNT, r16
   sts TCC0_CNT+1, r16
   
   ; Set period for ~300ms
   ldi r16, low((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A_NUM)
   sts TCC0_PER, r16
   ldi r16, high((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A_NUM)
   sts TCC0_PER+1, r16
   
   ; Enable timer overflow interrupt
   ldi r16, TC0_OVFIF_bm
   sts TCC0_INTFLAGS, r16     ; Clear any pending interrupts
   ldi r16, TC_OVFINTLVL_MED_gc
   sts TCC0_INTCTRLA, r16     ; Enable overflow interrupt
   
   ; Start timer with prescaler of 1024
   ldi r16, TC_CLKSEL_DIV1024_gc
   sts TCC0_CTRLA, r16

   sei
   
   pop r16
   ret

    TCC1_INIT:
   push r16
   
   ; Initialize timer
   ldi r16, 0
   sts TCC1_CNT, r16
   sts TCC1_CNT+1, r16
   
   ; Set period for ~300ms
   ldi r16, low((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A_NUM)
   sts TCC1_PER, r16
   ldi r16, high((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A_NUM)
   sts TCC1_PER+1, r16
   
   ; Enable timer overflow interrupt
   ldi r16, TC0_OVFIF_bm
   sts TCC1_INTFLAGS, r16     ; Clear any pending interrupts
   ldi r16, TC_OVFINTLVL_MED_gc
   sts TCC1_INTCTRLA, r16     ; Enable overflow interrupt
   
   ; Start timer with prescaler of 1024
   ldi r16, TC_CLKSEL_DIV1024_gc
   sts TCC1_CTRLA, r16
   
   pop r16
   ret

EBI_INIT:
	push r16
	ldi r16, 0b01010011
	sts PORTH_OUTSET, r16
	ldi r16, 0b00000100
	sts PORTH_OUTCLR, r16
	ldi r16, 0b01010111
	sts PORTH_DIRSET, r16
	ldi r16, 0xFF
	sts PORTK_DIRSET, r16
	ldi r16, 0b00000001
	sts EBI_CTRL, r16

	;CS2
	ldi r16, 0b00010101 
	sts EBI_CS2_CTRLA, r16 
	ldi r16, byte2(IO_START_ADDR1) 
	sts EBI_CS2_BASEADDR, r16 
	ldi r16, byte3(IO_START_ADDR1) 
	sts EBI_CS2_BASEADDR+1, r16 
	pop r16
	ret

	;CS3
	ldi r16, 0b00010101 
	sts EBI_CS3_CTRLA, r16 
	ldi r16, byte2(IO_START_ADDR2) 
	sts EBI_CS3_BASEADDR, r16 
	ldi r16, byte3(IO_START_ADDR2) 
	sts EBI_CS3_BASEADDR+1, r16 
	pop r16
	ret

	TIMER_OVF_ISR:
    push r17
	push r18
    
	ldi r18, 0b10000000
    ; Clear overflow flag
    ldi r17, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r17

	;Toggle led bit7
	lds r17, PORTC_OUT

	; If it is clear (on) we set it (off)
	sbrc r17, 7
	sts PORTC_OUTSET, r18
	
	; If it is set (off) we clear it (set)
	sbrs r17, 7
	sts PORTC_OUTCLR, r18

	; Clears the count register
   clr r16
   sts TCC0_CNT, r16
   sts (TCC0_CNT+1), r16

    pop r18
    pop r17
    reti