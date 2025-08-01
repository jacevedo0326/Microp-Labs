;******************************************************************************
; lab2_4.asm - LED Animation Creator Program
; 
; This program implements an LED animation creator using:
; - DIP switches for LED pattern input
; - Tactile switches for control (store frame, play/edit mode)
; - LED display for visual output
; - Memory storage for animation frames
; - Timer/Counter for timing and debouncing
;******************************************************************************

;*******INCLUDES*************************************
.include "ATxmega128a1udef.inc"      ; Include AVR definitions

;*******DEFINED SYMBOLS******************************
; Memory configuration for animation storage
.equ ANIMATION_START_ADDR = 0x2000    ; Start address for animation data
.equ ANIMATION_SIZE = 0x3FFF          ; Size of animation storage space

; Bit masks for easy bit manipulation
.equ BIT0_bm = 0x01 << 0             ; Bit 0 mask
.equ BIT1_bm = 0x01 << 1             ; Bit 1 mask
.equ BIT2_bm = 0x01 << 2             ; Bit 2 mask
.equ BIT3_bm = 0x01 << 3             ; Bit 3 mask
.equ BIT4_bm = 0x01 << 4             ; Bit 4 mask
.equ BIT5_bm = 0x01 << 5             ; Bit 5 mask
.equ BIT6_bm = 0x01 << 6             ; Bit 6 mask
.equ BIT7_bm = 0x01 << 7             ; Bit 7 mask

; Switch configuration
.equ S1_bm = BIT2_bm                 ; Switch 1 mask (Play/Edit switch)
.equ S2_bm = BIT3_bm                 ; Switch 2 mask (Store Frame switch)
.equ S1_bp = 2                       ; Switch 1 bit position
.equ S2_bp = 3                       ; Switch 2 bit position

; Timer/Counter configuration
.equ CLK_PRE = 1024                  ; Clock prescaler value
.equ FRAME_PER_RECIP_A = 5           ; Frame rate (5 Hz)
.equ F_CPU = 2000000                 ; CPU frequency (2 MHz)

;*******MEMORY ALLOCATION***************************
.dseg
.org ANIMATION_START_ADDR             ; Set memory start address
ANIMATION:
.byte ANIMATION_SIZE                  ; Allocate memory for animation

;*******MAIN PROGRAM********************************
.cseg
.org 0x0
    rjmp MAIN                        ; Reset vector

.org 0x100                           ; Main program start
MAIN:
    rcall IO_INIT                    ; Initialize I/O ports
    rcall TC_INIT                    ; Initialize Timer/Counter

    ; Initialize memory pointers
    ldi XH, HIGH(ANIMATION)          ; X pointer for storing frames
    ldi XL, LOW(ANIMATION)
    ldi YH, HIGH(ANIMATION)          ; Y pointer for playing frames
    ldi YL, LOW(ANIMATION)

;*******EDIT MODE**********************************
EDIT:
    ; Reset pointers and clear animation memory
    ldi XH, HIGH(ANIMATION)
    ldi XL, LOW(ANIMATION)
    ldi YH, HIGH(ANIMATION)
    ldi YL, LOW(ANIMATION)

    ; Clear animation memory
    ldi r18, HIGH(ANIMATION + ANIMATION_SIZE)
    ldi r19, LOW(ANIMATION + ANIMATION_SIZE)
CLEAR_LOOP:
    clr r17                          ; Clear register
    st X+, r17                       ; Store zero and increment pointer
    cp XL, r19                       ; Check if reached end
    cpc XH, r18
    brlo CLEAR_LOOP

    ; Reset X pointer after clearing
    ldi XH, HIGH(ANIMATION)
    ldi XL, LOW(ANIMATION)

EDIT_LOOP:
    ; Check for play mode request
    lds r16, PORTF_IN
    sbrs r16, S1_bp                  ; Skip if S1 not pressed
    rjmp PLAY                        ; Switch to play mode if pressed

    ; Update LED display with current switch states
    lds r16, PORTA_IN                ; Read DIP switches
    sts PORTC_OUT, r16              ; Display on LEDs

    ; Check for frame storage request
    lds r16, PORTF_IN
    sbrc r16, S2_bp                  ; Skip if S2 pressed
    rjmp EDIT_LOOP                   ; Continue loop if not pressed

    ; Debounce button press
Debounce1:
    lds r17, TCC0_INTFLAGS          ; Check timer overflow
    sbrs r17, TC0_OVFIF_bp          ; Skip if overflow occurred
    rjmp Debounce1                   ; Keep waiting if no overflow
    
    ; Clear overflow flag
    ldi r17, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r17

    ; Verify button still pressed
    lds r16, PORTF_IN
    sbrc r16, S2_bp                  ; Skip if still pressed
    rjmp EDIT_LOOP                   ; Button released, return to loop

    ; Store current frame
    lds r16, PORTA_IN                ; Read switch values
    st X+, r16                       ; Store in memory and increment pointer

    ; Wait for button release
STORE_FRAME_SWITCH_RELEASE_WAIT_LOOP:
    lds r16, PORTF_IN
    sbrs r16, S2_bp                  ; Skip if button released
    rjmp STORE_FRAME_SWITCH_RELEASE_WAIT_LOOP
    rjmp EDIT_LOOP                   ; Return to edit loop

;*******PLAY MODE**********************************
PLAY:
    ; Initialize playback pointer
    ldi YH, HIGH(ANIMATION)
    ldi YL, LOW(ANIMATION)

PLAY_LOOP:
    ; Check for edit mode request
    lds r16, PORTE_IN
    sbrs r16, 3                      ; Skip if button not pressed
    rjmp EDIT                        ; Return to edit mode if pressed

    ; Check if reached end of animation
    cp YL, XL                        ; Compare pointers
    cpc YH, XH
    breq RESET_Y                     ; Reset if at end

    ; Display current frame
    ld r16, Y+                       ; Load frame and increment pointer
    sts PORTC_OUT, r16              ; Display on LEDs

    ; Wait for frame timing
WAIT:
    lds r17, TCC0_INTFLAGS          ; Check timer overflow
    sbrs r17, TC0_OVFIF_bp          ; Skip if overflow occurred
    rjmp WAIT                        ; Keep waiting if no overflow

    ; Clear overflow flag
    ldi r17, TC0_OVFIF_bm
    sts TCC0_INTFLAGS, r17
    rjmp PLAY_LOOP                   ; Continue playing animation

;*******SUBROUTINES********************************
IO_INIT:
    push r16                         ; Save register

    ; Configure LED port
    ldi r16, 0xFF                    ; Set as output
    sts PORTC_DIR, r16
    sts PORTC_OUT, r16              ; Initialize all LEDs off

    ; Configure switch ports
    ldi r16, 0x0
    sts PORTF_DIRCLR, r16           ; Set as input
    ldi r16, 0x00
    sts PORTA_DIR, r16              ; Set as input

    pop r16                          ; Restore register
    ret

TC_INIT:
    push r16                         ; Save register

    ; Clear counter
    clr r16
    sts TCC0_CNT, r16
    sts (TCC0_CNT+1), r16

    ; Set period for 5Hz operation
    ldi r16, low((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A)
    sts TCC0_PER, r16
    ldi r16, high((F_CPU / CLK_PRE) / FRAME_PER_RECIP_A)
    sts (TCC0_PER + 1), r16

    ; Start timer with prescaler
    ldi r16, TC_CLKSEL_DIV1024_gc
    sts TCC0_CTRLA, r16

    pop r16                          ; Restore register
    ret

RESET_Y:
    ; Reset playback pointer to start
    ldi YH, HIGH(ANIMATION)
    ldi YL, LOW(ANIMATION)
    rjmp PLAY_LOOP                   ; Continue playing

DONE:
    rjmp DONE                        ; Infinite loop (never reached)