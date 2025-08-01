;***************************************************************************
;  File name: lab1.asm
;  Author:  Joshua Acevedo
;  Created: 2/6/2025 9:19:29 PM
;  Description: To filter data stored within a predefined input table
;              based on a set of given conditions and store
;              a subset of filtered values into an output table.
;***************************************************************************

;*********************************INCLUDES***********************************
.include "ATxmega128a1udef.inc"

;***************************END OF INCLUDES*********************************

;*********************************EQUATES**********************************
; potentially useful expressions
.equ    NULL = 0
.equ    ThirtySeven = 3*7 + 37/3 - (3-7)  ; 21 + 12 + 4

;***************************END OF EQUATES*********************************

;***************************MEMORY CONFIGURATION***************************
; program memory constants
.cseg
.org    0xCAFE
IN_TABLE:
    .db     27, 0b00110101, 'æ', 0xD6, 194, 0b11100100, 'J', 0116, 'Ú', 0b11110111, 0x47, 037, 'C', 35, 0x00
    .db     NULL

; label below is used to calculate size of input table
IN_TABLE_END:

; data memory allocation
.dseg
; initialize the output table starting address
.org    0x311A
OUT_TABLE:
    .byte   (IN_TABLE_END - IN_TABLE)

;*********************END OF MEMORY CONFIGURATION*************************

;***************************MAIN PROGRAM*********************************
.cseg
; configure the reset vector
.org    0x0
    rjmp    MAIN

; place main program after interrupt vectors
.org    0x100
MAIN:
    ; point appropriate indices to input/output tables
    ldi     YH, HIGH(OUT_TABLE)
    ldi     YL, LOW(OUT_TABLE)
    ldi     ZH, HIGH(IN_TABLE << 1)      ; For program memory
    ldi     ZL, LOW(IN_TABLE << 1)
    ldi     r18, byte3(IN_TABLE << 1)
    sts     CPU_RAMPZ, r18

; loop through input table, performing filtering and storing conditions
LOOP:
    elpm    R16, Z+                      ; load value from input table
    cpi     r16, 0                       ; check for end of table
    breq    DONE                         ; branch if end of table reached
    brne    CHECK_1                      ; otherwise continue to first check

CHECK_1:
    sbrc    r16, 7                       ; skip next if bit 7 is clear
    rjmp    FAILED_CHECK1                ; jump if bit 7 was set
    
    lsl     r16                          ; multiply by 2 (unsigned)
    cpi     r16, 70                      ; check if result >= 70
    brsh    GREATER_EQUAL_70             ; branch if greater or equal
    rjmp    LOOP                         ; otherwise return to loop

GREATER_EQUAL_70:
    subi    r16, 37                      ; subtract 37
    st      Y+, r16                      ; store result and increment Y
    rjmp    LOOP                         ; return to loop

FAILED_CHECK1:
    lsr     r16                          ; divide by 2
    cpi     r16, 110                     ; check if result < 110
    brlt    LESS_THAN_110                ; branch if less than 110
    rjmp    LOOP                         ; otherwise return to loop

LESS_THAN_110:
    subi    r16, -1                      ; add 1 (subtract -1)
    st      Y+, r16                      ; store result and increment Y
    rjmp    LOOP                         ; return to loop

; end of program (infinite loop)
DONE:
    rjmp    DONE

;************************END OF MAIN PROGRAM*****************************