.include "ATxmega128a1udef.inc"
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
 
LOOP:
   ldi r20, 8         ; Parameter for number of 10ms delays
   ldi r16, 0x01       ; Create bitmask for LED
   lds r17, PORTC_OUT  ; Get current LED state
   eor r17, r16        ; Toggle the LED bit
   sts PORTC_OUT, r17  ; Update LED output
   rcall DELAY_X_10MS  ; Wait X*10ms
   rjmp LOOP           ; Repeat forever
 
DELAY_10MS:
   push r16            ; Save registers we'll use
   push r17
  
   ldi r17, 10         ; Outer loop counter set to 10
outer:   
   ldi r16, 0          ; Reset inner counter each time
inner:   
   inc r16             ; Increment inner counter
   cpi r16, 250        ; Compare with 250
   brne inner          ; If not equal, continue inner loop
  
   dec r17             ; Decrement outer loop counter
   brne outer          ; If not zero, repeat outer loop
  
   pop r17             ; Restore registers
   pop r16
   ret
 
DELAY_X_10MS:
   push r20            ; Protect parameter register
   push r21            ; Protect counter register
  
   ldi r21, 0          ; Initialize counter
delay_x_loop:
   rcall DELAY_10MS    ; Delay 10ms
   inc r21             ; Increment our counter
   cp r21, r20         ; Compare with desired number of delays
   brne delay_x_loop   ; If not equal, do another 10ms delay
  
   pop r21             ; Restore registers
   pop r20
   ret
 
IO_INIT:
   push r16
  
   ldi r16, 0x01       ; Only set pin 0 as output
   sts PORTC_DIRSET, r16  ; Set pin direction using DIRSET
   sts PORTC_OUTSET, r16  ; Initialize output high using OUTSET
  
   pop r16
   ret