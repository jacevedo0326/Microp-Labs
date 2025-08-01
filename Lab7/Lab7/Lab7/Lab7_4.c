/*
 * Lab7_4.c
 *
 * Created: 4/7/2025
 * Author: joshua
 */ 
#include <avr/io.h>
#include <avr/interrupt.h>
#define F_CPU (2000000) 
#define SAMPLE_FREQ (147) 
#define CLK_PRESCA (64) 
// Function declaration
void adc_init(void);
void tcc0_init(void);
void led_init(void);
void event_init(void);
void usartd0_init(void);
void usartd0_out_char(char c);
void send_binary_data(int16_t data);
volatile int16_t adc_result; 
volatile uint8_t new_conversion_flag = 0; 
int main(void){

	led_init();
	usartd0_init();
	event_init(); 
	tcc0_init();   
	adc_init();    
	
	// Enable global interrupts
	sei();
	
	while(1) {
		// Check flag
		if(new_conversion_flag) {
			// Clear it
			new_conversion_flag = 0;
			
			// Send binary data to pc
			send_binary_data(adc_result);
		}
	}
}
void tcc0_init(void){
	// Clear the count register
	TCC0.CNT = 0;
	
	// Calculate period for 147 Hz
	uint16_t period = (uint16_t)(F_CPU / (CLK_PRESCA * SAMPLE_FREQ));
	TCC0.PER = period;
	
	// Start the timer with prescaler 64
	TCC0.CTRLA = TC_CLKSEL_DIV64_gc;
}
void adc_init(void)
{
	// 12-bit signed, right-adjusted mode
	ADCA.CTRLB = ADC_CONMODE_bm | ADC_RESOLUTION_12BIT_gc;
	
	// 2.5V voltage reference
	ADCA.REFCTRL = ADC_REFSEL_AREFB_gc;
	
	// Set ADC clock prescaler
	ADCA.PRESCALER = ADC_PRESCALER_DIV4_gc;
	
	// Differential input mode without gain
	ADCA.CH0.CTRL = ADC_CH_INPUTMODE_DIFFWGAIN_gc;
	
	// Set CDS+ to PIN1 and CDS- to PIN6
	ADCA.CH0.MUXCTRL = ADC_CH_MUXPOS_PIN1_gc | ADC_CH_MUXNEG_PIN6_gc;
	
	// Configure ADC event
	ADCA.EVCTRL = ADC_EVACT_CH0_gc | ADC_EVSEL_0123_gc;
	
	// Enable ADC interrupt
	ADCA.CH0.INTCTRL = ADC_CH_INTLVL_LO_gc | ADC_CH_INTMODE_COMPLETE_gc;
	
	// Enable low-level interrupts in the PMIC
	PMIC.CTRL |= PMIC_LOLVLEN_bm;
	
	// Enable ADC after all configurations are complete
	ADCA.CTRLA = ADC_ENABLE_bm;
}
void led_init(void){
	PORTD.DIRSET = PIN6_bm;  // Make blue light an output
	PORTD.OUTSET = PIN6_bm;  // blue light starts off
}
void event_init(void){
	// Configure Event Channel 0 to use TCC0 overflow as event source
	EVSYS.CH0MUX = EVSYS_CHMUX_TCC0_OVF_gc;
}
// ADC conversion complete interrupt handler
ISR(ADCA_CH0_vect) {
	// Read the ADC result
	adc_result = ADCA.CH0.RES;
	
	// Toggle the BLUE LED
	PORTD.OUTTGL = PIN6_bm;
	
	// Set the flag symboling we are ready to read
	new_conversion_flag = 1;
}
void usartd0_init(void)
{
	#define BSEL     (9)
	#define BSCALE   (-7)
	
	PORTD.OUTSET = PIN3_bm;
	PORTD.DIRSET = PIN3_bm;
	PORTD.DIRCLR = PIN2_bm;
	
	USARTD0.BAUDCTRLA = (uint8_t)BSEL;
	USARTD0.BAUDCTRLB = (uint8_t)((BSCALE << 4)|(BSEL >> 8));

	USARTD0.CTRLC = (USART_CMODE_ASYNCHRONOUS_gc |
	USART_PMODE_ODD_gc       |
	USART_CHSIZE_8BIT_gc)       &
	~USART_SBMODE_bm;
	
	USARTD0.CTRLB = USART_RXEN_bm | USART_TXEN_bm;
}
void usartd0_out_char(char c)
{
	while(!(USARTD0.STATUS & USART_DREIF_bm));
	USARTD0.DATA = c;
}
// Function to send binary data to SerialPlot
void send_binary_data(int16_t data)
{
	// Send Low byte
	usartd0_out_char((char)(data & 0xFF));
	
	// high byte
	usartd0_out_char((char)((data >> 8) & 0xFF));
}