/*
 * Lab7_5.c
 *
 * Created: 4/7/2025
 * Author: joshua
 */ 
#include <avr/io.h>
#include <avr/interrupt.h>

#define F_CPU (2000000)  // CPU frequency in Hz
#define SAMPLE_FREQ (147) // Target sampling frequency in Hz
#define CLK_PRESCA (64)  // Timer prescaler - adjusted for 147 Hz

// Function declaration
void adc_init(void);
void tcc0_init(void);
void led_init(void);
void event_init(void);
void usartd0_init(void);
void usartd0_out_char(char c);
void send_binary_data(int16_t data);

volatile int16_t adc_result; // Global variable to store ADC result
volatile uint8_t new_conversion_flag = 0; // Flag to indicate new conversion
volatile char current_input = 'B'; // Default to CdS cell (Brightness)

int main(void){
	// Initialize peripherals in proper order
	led_init();
	usartd0_init();
	event_init();  // Initialize event system first
	tcc0_init();   // Then start timer
	adc_init();    // Configure ADC to listen for events last
	
	// Set initial input source to CdS cell
	ADCA.CH0.MUXCTRL = ADC_CH_MUXPOS_PIN1_gc | ADC_CH_MUXNEG_PIN6_gc;
	
	// Enable global interrupts
	sei();
	
	while(1) {
		// Check if new conversion is available
		if(new_conversion_flag) {
			// Clear the flag
			new_conversion_flag = 0;
			
			// Send binary data to SerialPlot
			send_binary_data(adc_result);
		}
	}
}

void tcc0_init(void){
	// Clear the count register
	TCC0.CNT = 0;
	
	// Calculate period for 147 Hz overflow
	// period = F_CPU / (CLK_PRESCA * SAMPLE_FREQ)
	uint16_t period = (uint16_t)(F_CPU / (CLK_PRESCA * SAMPLE_FREQ));
	TCC0.PER = period;
	
	// Start the timer with prescaler 64
	TCC0.CTRLA = TC_CLKSEL_DIV64_gc;
}

void adc_init(void)
{
	// 12-bit signed, right-adjusted mode
	ADCA.CTRLB = ADC_CONMODE_bm | ADC_RESOLUTION_12BIT_gc;
	
	// 2.5V voltage reference (AREFA)
	ADCA.REFCTRL = ADC_REFSEL_AREFB_gc;
	
	// Set ADC clock prescaler
	ADCA.PRESCALER = ADC_PRESCALER_DIV4_gc;
	
	// Differential input mode without gain
	ADCA.CH0.CTRL = ADC_CH_INPUTMODE_DIFFWGAIN_gc;
	
	// Configure ADC to start conversion on Event Channel 0
	ADCA.EVCTRL = ADC_EVACT_CH0_gc | ADC_EVSEL_0123_gc;
	
	// Enable ADC interrupt on conversion complete
	ADCA.CH0.INTCTRL = ADC_CH_INTLVL_LO_gc | ADC_CH_INTMODE_COMPLETE_gc;
	
	// Enable low-level interrupts in the PMIC
	PMIC.CTRL |= PMIC_LOLVLEN_bm;
	
	// Enable ADC after all configurations are complete
	ADCA.CTRLA = ADC_ENABLE_bm;
}

void led_init(void){
	PORTD.DIRSET = PIN6_bm;  // Set BLUE_PWM LED pin as output
	PORTD.OUTSET = PIN6_bm;  // Initial state of LED
}

void event_init(void){
	// Configure Event Channel 0 to use TCC0 overflow as event source
	EVSYS.CH0MUX = EVSYS_CHMUX_TCC0_OVF_gc;
}

// ADC conversion complete interrupt handler
ISR(ADCA_CH0_vect) {
	// Read the ADC result
	adc_result = ADCA.CH0.RES;
	
	// Toggle the BLUE_PWM LED
	PORTD.OUTTGL = PIN6_bm;
	
	// Set the flag to indicate new conversion is available
	new_conversion_flag = 1;
}

void usartd0_init(void)
{
	#define BSEL     (32)
	#define BSCALE   (-7)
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

void usartd0_out_char(char c)
{
	while(!(USARTD0.STATUS & USART_DREIF_bm));
	USARTD0.DATA = c;
}

// Function to send binary data to SerialPlot
// SerialPlot expects data in little-endian format
void send_binary_data(int16_t data)
{
	// Send low byte first (little-endian)
	usartd0_out_char((char)(data & 0xFF));
	
	// Send high byte
	usartd0_out_char((char)((data >> 8) & 0xFF));
}

// USART receive interrupt handler
ISR(USARTD0_RXC_vect)
{
	// Read the received character
	char received_char = USARTD0.DATA;
	
	// Process command
	if (received_char == 'b') {
		// Switch to CdS cell input
		ADCA.CH0.MUXCTRL = ADC_CH_MUXPOS_PIN1_gc | ADC_CH_MUXNEG_PIN6_gc;
		current_input = 'b';
	}
	else if (received_char == 'f') {
		// Switch to analog input jumper J3
		// PIN5 is the positive input and PIN4 is the negative input for J3
		ADCA.CH0.MUXCTRL = ADC_CH_MUXPOS_PIN5_gc | ADC_CH_MUXNEG_PIN4_gc;
		current_input = 'f';
	}
	// Ignore other characters
}