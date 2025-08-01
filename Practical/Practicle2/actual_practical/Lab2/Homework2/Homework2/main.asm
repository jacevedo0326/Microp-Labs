;
; HW2.asm
;
; Created: 2/23/2025 2:16:11 PM
; Author : Joshua Acevedo
;
;**Includes**
.include "ATxmega128a1udef.inc"
;**End of Includes**
;**Defines*
.equ STACK_INIT = 0x3FFF
; Colors - Using definitions from example
.equ BIT4 = 0b00010000        ; Red LED on PD4
.equ BIT5 = 0b00100000        ; Green LED on PD5
.equ BIT6 = 0b01000000        ; Blue LED on PD6
.equ BIT456 = 0b01110000      ; All LEDs

; Button pins
.equ S1_bp = 2                ; Switch 1 bit position (Port F)
.equ S2_bp = 3                ; Switch 2 bit position (Port F)
.equ MEM_bp = 2               ; Membase button bit position (Port E)

; Button masks
.equ S1_bm = (1 << S1_bp)     ; Switch 1 mask
.equ S2_bm = (1 << S2_bp)     ; Switch 2 mask
.equ MEM_bm = (1 << MEM_bp)   ; Membase switch mask

; Timer stuff
.equ PER = 10000              ; Timer period value

; PWM settings - Using inverted duty cycles (since LEDs are active low)
.equ PWM_RED = 7500           ; 75% duty cycle (25% brightness)
.equ PWM_GREEN = 5000         ; 50% duty cycle (50% brightness)
.equ PWM_BLUE = 2500          ; 25% duty cycle (75% brightness)

; LED states
.equ STATE_OFF = 0
.equ STATE_RED = 1
.equ STATE_BLUE = 2
.equ STATE_GREEN = 3
;**End of Defines**

;**Memory**
.dseg
current_state: .byte 1     ; Current LED state (0=off, 1=red, 2=blue, 3=green)
;**End of Memory**

.cseg
.org 0x0000
    rjmp MAIN                 ; Reset vector

; Port F interrupt vectors
.org PORTF_INT0_vect
    rjmp PORTF_INT0_ISR       ; PORTF INT0 (S1 - Red button)

.org PORTF_INT1_vect
    rjmp PORTF_INT1_ISR       ; PORTF INT1 (S2 - Blue button)

; Port E interrupt vectors
.org PORTE_INT0_vect
    rjmp PORTE_INT0_ISR       ; PORTE INT0 (Membase - Green button)

.org 0x0200               ; Skip to avoid interrupt vectors
MAIN:
    ; Initialize stack pointer
    ldi r16, low(STACK_INIT)
    out CPU_SPL, r16
    ldi r16, high(STACK_INIT)
    out CPU_SPH, r16
    
    ; Initialize state to OFF
    ldi r16, STATE_OFF
    sts current_state, r16
    
    ; Initialize Everything
    rcall INIT_PORTS
    rcall INIT_INTERRUPTS
    rcall INIT_TIMER
    
    ; Enable global interrupts
    sei
    
MAIN_LOOP:
    rjmp MAIN_LOOP    ; Just wait for button interrupts

; Port F INT0 ISR - Red button (S1)
PORTF_INT0_ISR:
    push r16
    
    ; Turn off all LEDs (active low, so set high)
    ldi r16, BIT456
    sts PORTD_OUTSET, r16
    
    ; Set state to RED
    ldi r16, STATE_RED
    sts current_state, r16
    
    ; Configure PORTD for LED output
    ldi r16, 0x11           ; USART0 to PD4 (bit 4)
    sts PORTD_REMAP, r16
    
    ; Set PWM value for RED
    ldi r16, low(PWM_RED)
    sts TCC0_CCA, r16
    ldi r16, high(PWM_RED)
    sts TCC0_CCA+1, r16
    
    ; Configure PWM with output on CCA
    ldi r16, TC_WGMODE_SS_gc | (1 << 4) | (1 << 0)  ; Single slope | CCAEN | CCAEN_INVERT
    sts TCC0_CTRLB, r16
    
    ; Clear interrupt flag
    ldi r16, (1<<0)
    sts PORTF_INTFLAGS, r16
    
    pop r16
    reti

; Port F INT1 ISR - Blue button (S2)
PORTF_INT1_ISR:
    push r16
    
    ; Turn off all LEDs (active low, so set high)
    ldi r16, BIT456
    sts PORTD_OUTSET, r16
    
    ; Set state to BLUE
    ldi r16, STATE_BLUE
    sts current_state, r16
    
    ; Configure PORTD for LED output
    ldi r16, 0x33           ; USART0 to PD6 (bit 6)
    sts PORTD_REMAP, r16
    
    ; Set PWM value for BLUE
    ldi r16, low(PWM_BLUE)
    sts TCC0_CCC, r16
    ldi r16, high(PWM_BLUE)
    sts TCC0_CCC+1, r16
    
    ; Configure PWM with output on CCC
    ldi r16, TC_WGMODE_SS_gc | (1 << 6) | (1 << 2)  ; Single slope | CCCEN | CCCEN_INVERT
    sts TCC0_CTRLB, r16
    
    ; Clear interrupt flag
    ldi r16, (1<<1)
    sts PORTF_INTFLAGS, r16
    
    pop r16
    reti

; Port E INT0 ISR - Green button (Membase)
PORTE_INT0_ISR:
    push r16
    
    ; Turn off all LEDs (active low, so set high)
    ldi r16, BIT456
    sts PORTD_OUTSET, r16
    
    ; Set state to GREEN
    ldi r16, STATE_GREEN
    sts current_state, r16
    
    ; Configure PORTD for LED output
    ldi r16, 0x22           ; USART0 to PD5 (bit 5)
    sts PORTD_REMAP, r16
    
    ; Set PWM value for GREEN
    ldi r16, low(PWM_GREEN)
    sts TCC0_CCB, r16
    ldi r16, high(PWM_GREEN)
    sts TCC0_CCB+1, r16
    
    ; Configure PWM with output on CCB
    ldi r16, TC_WGMODE_SS_gc | (1 << 5) | (1 << 1)  ; Single slope | CCBEN | CCBEN_INVERT
    sts TCC0_CTRLB, r16
    
    ; Clear interrupt flag
    ldi r16, (1<<0)
    sts PORTE_INTFLAGS, r16
    
    pop r16
    reti

INIT_PORTS:
    push r16
    
    ; Setup LED outputs
    ldi r16, BIT456         ; Bits 4,5,6 as outputs
    sts PORTD_DIRSET, r16  
    
    ; Set all LEDs off initially (active low, so set high)
    ldi r16, BIT456    
    sts PORTD_OUTSET, r16
    
    ; Setup button inputs on Port F
    ldi r16, 0x00
    sts PORTF_DIRCLR, r16
    
    ; Setup button input on Port E
    ldi r16, 0x00
    sts PORTE_DIRCLR, r16
    
    ; Configure button pins with pull-ups and falling edge sensing
    ldi r16, PORT_OPC_PULLUP_gc | PORT_ISC_FALLING_gc
    sts PORTF_PIN2CTRL, r16  ; S1 - Red
    sts PORTF_PIN3CTRL, r16  ; S2 - Blue
    sts PORTE_PIN2CTRL, r16  ; Membase - Green
    
    pop r16
    ret

INIT_INTERRUPTS:
    push r16
    
    ; Set Port F interrupt sources
    ldi r16, S1_bm
    sts PORTF_INT0MASK, r16  ; S1 for INT0
    
    ldi r16, S2_bm
    sts PORTF_INT1MASK, r16  ; S2 for INT1
    
    ; Set Port E interrupt source
    ldi r16, MEM_bm
    sts PORTE_INT0MASK, r16  ; Membase for INT0
    
    ; Enable medium level interrupts for Port F
    ldi r16, PORT_INT0LVL_MED_gc | PORT_INT1LVL_MED_gc
    sts PORTF_INTCTRL, r16
    
    ; Enable medium level interrupt for Port E
    ldi r16, PORT_INT0LVL_MED_gc
    sts PORTE_INTCTRL, r16
    
    ; Enable medium-level interrupts in PMIC
    ldi r16, PMIC_MEDLVLEN_bm
    sts PMIC_CTRL, r16
    
    ; Clear any pending interrupts
    ldi r16, 0xFF
    sts PORTF_INTFLAGS, r16
    sts PORTE_INTFLAGS, r16
    
    pop r16
    ret

INIT_TIMER:
    push r16
    
    ; Initialize timer counter to 0
    ldi r16, 0
    sts TCC0_CNT, r16
    sts TCC0_CNT+1, r16
    
    ; Set period register for PWM
    ldi r16, low(PER)
    sts TCC0_PER, r16
    ldi r16, high(PER)
    sts TCC0_PER+1, r16
    
    ; Initialize compare registers with default values
    ; Compare A (Red)
    ldi r16, low(PWM_RED)
    sts TCC0_CCA, r16
    ldi r16, high(PWM_RED)
    sts TCC0_CCA+1, r16
    
    ; Compare B (Green)
    ldi r16, low(PWM_GREEN)
    sts TCC0_CCB, r16
    ldi r16, high(PWM_GREEN)
    sts TCC0_CCB+1, r16
    
    ; Compare C (Blue)
    ldi r16, low(PWM_BLUE)
    sts TCC0_CCC, r16
    ldi r16, high(PWM_BLUE)
    sts TCC0_CCC+1, r16
    
    ; Configure for Single Slope PWM mode
    ldi r16, TC_WGMODE_SS_gc
    sts TCC0_CTRLB, r16
    
    ; Clear any pending timer interrupt flags
    ldi r16, 0xFF
    sts TCC0_INTFLAGS, r16
    
    ; Start timer with prescaler of 64
    ldi r16, TC_CLKSEL_DIV64_gc
    sts TCC0_CTRLA, r16
    
    pop r16
    ret