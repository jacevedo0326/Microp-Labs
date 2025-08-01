/*
 * Lab8.c
 *
 * Created: 4/14/2025 11:59:43 AM
 * Author : joshu
 */ 

#include <avr/io.h>
#include <avr/interrupt.h>  
extern void clock_init(void);
// Function prototypes
void dac_init(void);
void usartd0_init(void);
uint16_t volatile voltage = 0;
int main(void)
{
    clock_init();
	dac_init();
	usartd0_init();
	sei();
	while(1){
		// Ensure that the register is empty before starting new conversion
		while(!(DACA.STATUS & DAC_CH0DRE_bm));
		
		// Write digital data to the CH0data register
		//1.3 = 2.5x/0xFFF ; x=0x851 ; fff = 4095
		DACA.CH0DATA = voltage;
		
	}
}

void dac_init(void){
	// Use only Channel 0
	DACA.CTRLB = DAC_CHSEL_SINGLE_gc;
	
	// Use arefb (2.5v). Data is right adjusted
	DACA.CTRLC = DAC_REFSEL_AREFB_gc;
	
	// Enable channel 0, as well as the overall DAC module
	
	DACA.CTRLA = DAC_CH0EN_bm | DAC_ENABLE_bm;
}
void usartd0_init(void)
{
	#define BSEL     (4)
	#define BSCALE   (2)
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
	PMIC.CTRL = PMIC_LOLVLEN_bm;
}

ISR(USARTD0_RXC_vect)
{
	// Read the received character
	char received_char = USARTD0.DATA;
	
	// Echo the character back to confirm reception
	while(!(USARTD0.STATUS & USART_DREIF_bm));
	USARTD0.DATA = received_char;
	
	
	// Process command based on the received character
	switch(received_char) {
		case 'E':  // 1V
		voltage = 0x666;
		break;
		
		case 'R':  // 1.5V
		voltage = 0x999;
		break;
		
		case 'T':  // D6
		voltage = 0xfff;
		break;
		default:
		// Any other character
		TCC0.CTRLA = TC_CLKSEL_OFF_gc;
		TCC1.CTRLA = TC_CLKSEL_OFF_gc;
		break;
	}
}