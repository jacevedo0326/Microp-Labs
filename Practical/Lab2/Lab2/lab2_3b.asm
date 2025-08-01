;**Includes**
.include "ATxmega128a1udef.inc"
;**End OF Includes**
;**Symbols**
.equ CLK_PRE = 1024
.equ FRAME_PER_A = 0.044 ;44 MS
.equ FRAME_PER_RECIP_A_NUM =  6
.equ FRAME_PER_RECIP_A_DEN =  3
.equ F_CPU = 2000000
;**Symbols**
.cseg
.org 0x0
   rjmp MAIN
.org 0x100
MAIN:
   ; Initialize stack pointer
   ldi r16, 0xFF
   sts CPU_SPL, r16
   ldi r16, 0x3F
   sts CPU_SPH, r16

   rcall IO_INIT
   rcall TCC0_INIT
   ldi r20, -1 ; This is the clock
LOOP:
	inc r20
    ; Check clock
   lds r17, TCC0_INTFLAGS ; loads the interupt flag into r17
   sbrs r17, TC0_OVFIF_bp ; Checks the bit which tells us about overflow and skips if it is set
   rjmp LOOP
   ; Off pin
   ldi r16, 0x01
   sts PORTC_OUT, r16
   ;Clear overflow
   ldi r17, TC0_OVFIF_bm
   sts TCC0_INTFLAGS, r17
ON_STAGE:
   ; Check clock
   lds r17, TCC0_INTFLAGS ; loads the interupt flag into r17
   sbrs r17, TC0_OVFIF_bp ; Checks the bit which tells us about overflow and skips if it is set
   rjmp ON_STAGE
   ;on pin
   ldi r16, 0x00
   sts PORTC_OUT, r16
;Clear overflow
   ldi r17, TC0_OVFIF_bm
   sts TCC0_INTFLAGS, r17
   ;go back
   rjmp LOOP

IO_INIT:
   push r16

   ldi r16, 0x01       ; Only set pin 0 as output
   sts PORTC_DIRSET, r16  ; Set pin direction using DIRSET
   sts PORTC_OUTSET, r16  ; Initialize output high using OUTSET

   pop r16
   ret
TCC0_INIT:
   ; Protect the necessary registers
   push r16

   clr r16
   ; Clears the count register
   sts TCC0_CNT, r16
   sts (TCC0_CNT+1), r16

   ;set TCC0 period register 
   ldi r16, low((F_CPU / CLK_PRE) / (FRAME_PER_RECIP_A_NUM/FRAME_PER_RECIP_A_DEN))
   sts TCC0_PER, r16
   ldi r16, high((F_CPU / CLK_PRE) / (FRAME_PER_RECIP_A_NUM/FRAME_PER_RECIP_A_DEN))
   sts (TCC0_PER + 1), r16
   ; Start timer with prescaler of 64
   ldi r16, TC_CLKSEL_DIV1024_gc
   sts TCC0_CTRLA, r16
   ; Recover the necessary registers
   pop r16

   ; Return
   ret