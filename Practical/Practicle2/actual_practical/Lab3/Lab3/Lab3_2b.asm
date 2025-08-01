;*******************Includes*******************
.include "ATxmega128a1udef.inc"

;*******************Definitions*******************
.equ STACK_INIT = 0x3FFF
.equ S1_bm = (1<<2)        ; Switch 1 mask (PF2)
.equ LED_PORT = PORTC_OUT  ; LED output port
;Timer stuff
.equ CLK_PRE = 1024
.equ F_CPU = 2000000
.equ FRAME_PER_RECIP_A_NUM = 5
;*******************Data Memory*******************
.dseg
debounce_flag: .byte 1     ; Add flag in data memory

;*******************Code*******************
.cseg 
.org 0x0
    rjmp MAIN

; Interrupt vector for PORTF INT0
.org PORTF_INT0_vect
    rjmp EXT_INTR_ISR

; Timer overflow vector
.org TCC0_OVF_vect
    rjmp TIMER_OVF_ISR

.org 0x0200
MAIN:
    ; Initialize stack pointer
    ldi r16, low(STACK_INIT)
    out CPU_SPL, r16
    ldi r16, high(STACK_INIT)
    out CPU_SPH, r16

    ; Initialize counter
    ldi r16, 0              ; Start counter at 0
    
    ; Initialize debounce flag
    ldi r17, 0
    sts debounce_flag, r17
    
    rcall IO_INIT
    rcall INIT_INTERRUPT
    rcall TCC0_INIT
    
    ; Enable global interrupts
    sei

MAIN_LOOP:
    mov r17, r16           ; Copy counter value
    com r17                ; Invert for active low LEDs
    sts LED_PORT, r17      ; Update LED display
    rjmp MAIN_LOOP        ; Wait for interrupts

IO_INIT:
    push r16    
    
    ldi r16, 0xFF
    sts PORTC_OUT, r16  ; Set LEDs initially off (all 1s)
    sts PORTC_DIR, r16  ; Set PORTC as outputs for LEDs
    
    ldi r16, 0x00
    sts PORTF_DIR, r16  ; Set PORTF as inputs for switches
    
    pop r16
    ret

INIT_INTERRUPT:
    push r16
    
    ; Set PF2 as interrupt source
    ldi r16, S1_bm
    sts PORTF_INT0MASK, r16
    
    ; Configure interrupt for falling edge
    ldi r16, PORT_ISC_FALLING_gc
    sts PORTF_PIN2CTRL, r16
    
    ; Enable medium-level interrupt
    ldi r16, PORT_INT0LVL_MED_gc
    sts PORTF_INTCTRL, r16
    
    ; Enable medium-level interrupts in PMIC
    ldi r16, PMIC_MEDLVLEN_bm
    sts PMIC_CTRL, r16
    
    pop r16
    ret

TCC0_INIT:
    push r16
    
    ; Initialize timer for debouncing
    ldi r16, 0
    sts TCC0_CNT, r16
    sts TCC0_CNT+1, r16
    
    ; Set period for ~77ms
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
    
    pop r16
    ret

EXT_INTR_ISR:
    push r17
    
    ; Check if we're already debouncing
    lds r17, debounce_flag
    cpi r17, 1
    breq skip_increment    ; Skip if we're in debounce period
    
    ; Start debounce period
    ldi r17, 1
    sts debounce_flag, r17
    
    ; Reset and start timer
    ldi r17, 0
    sts TCC0_CNT, r17
    sts TCC0_CNT+1, r17
    
    ; Increment counter
    inc r16
    
skip_increment:
    ; Clear interrupt flag
    ldi r17, (1<<0)
    sts PORTF_INTFLAGS, r17
    
    pop r17
    reti

TIMER_OVF_ISR:
    push r17
    
    ; Clear debounce flag
    ldi r17, 0
    sts debounce_flag, r17
    
    ; Clear overflow flag
    ldi r17, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r17
    
    pop r17
    reti