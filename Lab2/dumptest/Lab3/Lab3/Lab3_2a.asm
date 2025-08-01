/*
 * Lab3_2b.asm
 *
 *  Created: 2/22/2025 4:42:42 PM
 *   Author: Joshua Acevedo
 */ 
;*******************Includes*******************
.include "ATxmega128a1udef.inc"

;*******************Definitions*******************
.equ STACK_INIT = 0x3FFF
.equ S1_bm = (1<<2)        ; Switch 1 mask (PF2)
.equ LED_PORT = PORTC_OUT  ; LED output port

;*******************Code*******************
.cseg 
.org 0x0000
    rjmp MAIN

; Interrupt vector for PORTF INT0
.org PORTF_INT0_vect
    rjmp EXT_INTR_ISR

.org 0x0200
MAIN:
    ; Initialize stack pointer
    ldi r16, low(STACK_INIT)
    out CPU_SPL, r16
    ldi r16, high(STACK_INIT)
    out CPU_SPH, r16

    ; Initialize counter
    ldi r16, 0              ; Start counter at 0
    
    rcall IO_INIT
    rcall INIT_INTERRUPT
    
    ; Enable global interrupts
    sei

MAIN_LOOP:
    mov r17, r16           ; Copy counter value
    com r17                ; Invert for active low LEDs
    sts LED_PORT, r17      ; Update LED display
    rjmp MAIN_LOOP        ; Wait for interrupts

IO_INIT:
    push r17
    
    ; Configure PORTC (LEDs) as outputs
    ldi r17, 0xFF
    sts PORTC_DIR, r17
    sts PORTC_OUT, r17     ; All LEDs off initially
    
    ; Configure PORTF (switches) as inputs with pull-ups
    ldi r17, 0x00
    sts PORTF_DIR, r17     ; Set as inputs
    ldi r17, (1<<3) | (1<<2)   ; Enable pull-ups on PF2 and PF3
    sts PORTF_PIN2CTRL, r17    ; Configure PF2 with pull-up
    
    pop r17
    ret

INIT_INTERRUPT:
    push r17
    
    ; Set PF2 as interrupt source
    ldi r17, S1_bm
    sts PORTF_INT0MASK, r17
    
    ; Configure interrupt for falling edge
    ldi r17, PORT_ISC_FALLING_gc
    sts PORTF_PIN2CTRL, r17
    
    ; Enable medium-level interrupt
    ldi r17, PORT_INT0LVL_MED_gc
    sts PORTF_INTCTRL, r17
    
    ; Enable medium-level interrupts in PMIC
    ldi r17, PMIC_MEDLVLEN_bm
    sts PMIC_CTRL, r17
    
    pop r17
    ret

EXT_INTR_ISR:
    push r17
    
    inc r16                 ; Increment counter
    
    ; Clear interrupt flag
    ldi r17, (1<<0)
    sts PORTF_INTFLAGS, r17
    
    pop r17
    reti