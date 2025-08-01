;*******************Includes*******************
.include "ATxmega128a1udef.inc"
;*******************End of Includes*******************
;*******************Defenitions*******************

;*******************End of Defenitions*******************
;*******************Memory*******************
;*******************End of Memory*******************
;*******************Set up*******************
.cseg 
.org 0x0
rjmp MAIN
.org 0x100

MAIN:
; Initialize the stack
ldi r16, 0xFF
sts CPU_SPL, r16
ldi r16, 0x3F
sts CPU_SPH, r16

ldi r16, 0x49
push r16
ldi r16, 0x51
push r16
rcall SUB_EX1
pop r16
sts 0x3744, r16

LOOP:
rjmp LOOP



SUB_EX1:
pop r16
pop r17
pop r18
pop r19
pop r20

adc r19, r20

lsr r19

push r20
push r19
push r18
push r17
push r16
ret

SUB_EX2:
; Initialize the stack
ldi r16, 0xFF
sts CPU_SPL, r16
ldi r16, 0x3F
sts CPU_SPH, r16

pop r16
pop r17
pop r16
pop r17
pop r16
pop r17
adc r16, r17

lsr r16


push r16
ret