/*
 * practicalpractice.c
 *
 * Created: 4/20/2025 2:11:47 PM
 * Author : Joshua
 */ 
/* Lets try to figure out a way to cause an interrupt to a different pin depending on which key press is used. If S is used then use PWD, if S is pressed again then stop PWD*/ 
#include <avr/io.h>
#include <avr/interrupt.h>

//Function prototypes
void usartd0_init(void);
void led_init(void);
void interrupt_init(void);
int main(void)
{
    usartd0_init();
	led_init();
	interrupt_init();
    while (1) 
    {
    }
}
void usartd0_init(void)
{
	#define BSEL     (1)
	#define BSCALE   (-2)
	/* Configure relevant TxD and RxD pins. */
	PORTD.OUTSET = PIN3_bm;
	PORTD.DIRSET = PIN3_bm;
	PORTD.DIRCLR = PIN2_bm;
	/* Configure baud rate. */
	USARTD0.BAUDCTRLA = (uint8_t)BSEL;
	USARTD0.BAUDCTRLB = (uint8_t)((BSCALE << 4)|(BSEL >> 8));
	/* Configure remainder of serial protocol. */
	USARTD0.CTRLC = (USART_CMODE_ASYNCHRONOUS_gc |
	USART_PMODE_ODD_gc       |
	USART_CHSIZE_8BIT_gc)       &
	~USART_SBMODE_bm;
	/* Enable receiver and/or transmitter systems. */
	USARTD0.CTRLB = USART_RXEN_bm | USART_TXEN_bm;
	
	/* Enable USART receive interrupt */
	USARTD0.CTRLA = USART_RXCINTLVL_LO_gc;
}
ISR(USARTD0_RXC_vect)
{
	// Read the received character
	char received_char = USARTD0.DATA;
	
	// Echo the character back to confirm reception
	while(!(USARTD0.STATUS & USART_DREIF_bm));
	USARTD0.DATA = received_char;
	
	if(received_char == 'S'){
		PORTC.OUTCLR = PIN3_bm;
	}
	
	if(received_char == 'X'){
		PORTC.OUTSET = PIN3_bm;
	}
}

void led_init(void){
	PORTD.DIRSET = PIN6_bm;  // Make blue light an output
	PORTD.OUTSET = PIN6_bm;  // blue light starts off
}

void interrupt_init(void){
	uint8_t interrupt_pin = PIN3_bm;
	PORTC.INT0MASK = interrupt_pin;
	
	PORTC.DIRCLR = interrupt_pin;
	
	PORTC.INTCTRL = PMIC_MEDLVLEX_bm;
	
	PORTC.PIN3CTRL = 0b01000011;
	
	PMIC.CTRL = PMIC_MEDLVLEN_bm | PMIC_LOLVLEN_bm;
	
	sei();
}

ISR(PORTC_INT0_vect){
	PORTD.OUTCLR = PIN6_bm;
}