;
; Practical.asm
;
; Created: 3/12/2025 4:11:58 PM
; Author : Joshua
;


;***Definitions***
.equ SRAM_START_ADDR = 0x0
.equ IO_START_ADDR  = 0x6000
.equ TABLE_ADDR = 0x2000

;Timer stuff
.equ CLK_PRE = 1024
.equ F_CPU = 2000000
.equ FRAME_PER_RECIP_A_NUM = 3

;***Includes***
.include "ATxmega128a1udef.inc"
;***Data Memory***,

;***Code***
.cseg
.org 0x0
rjmp MAIN
; Timer overflow vector
.org TCC0_OVF_vect
   rjmp TIMER_OVF_ISR
.org 0x0200

MAIN:
   ; initialize the stack pointer, stack at 0x3FFF
   ldi r16, 0xFF
   sts CPU_SPL, r16
   ldi r16, 0x3F
   sts CPU_SPH, r16
   
   ;call the inits
   rcall EBI_INIT
   rcall TCC0_INIT

   ;Start the x, y, and Z pointer
   
   ;X points to the IO start address
   ldi	XL, LOW(IO_START_ADDR)
   ldi	XH, HIGH(IO_START_ADDR)
   ldi r16, byte3(IO_START_ADDR)
   out	CPU_RAMPX, r16

   ;Y points to the SRAM start address
   ldi	YL, LOW(SRAM_START_ADDR)
   ldi	YH, HIGH(SRAM_START_ADDR)
   ldi r16, byte3(SRAM_START_ADDR)
   out	CPU_RAMPY, r16

   ;z points to the table start address, we use Z because this is in CSEG
   ldi	ZL, LOW(TABLE_ADDR << 1)
   ldi	ZH, HIGH(TABLE_ADDR << 1)
   ldi r16, byte3(TABLE_ADDR <<1)
   out	CPU_RAMPZ, r16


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
   ;Initiate CS2
   ldi r16, 0b00011101 
   sts EBI_CS0_CTRLA, r16
   ldi r16, byte2(IO_START_ADDR) 
   sts EBI_CS0_BASEADDR, r16 
   ldi r16, byte3(IO_START_ADDR) 
   sts EBI_CS0_BASEADDR+1, r16 
   ;Initiate CS2
   ldi r16, 0b00000001 
   sts EBI_CS2_CTRLA, r16 
   ldi r16, byte2(IO_START_ADDR) 
   sts EBI_CS2_BASEADDR, r16 
   ldi r16, byte3(IO_START_ADDR) 
   sts EBI_CS2_BASEADDR+1, r16 
   pop r16
   ret