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