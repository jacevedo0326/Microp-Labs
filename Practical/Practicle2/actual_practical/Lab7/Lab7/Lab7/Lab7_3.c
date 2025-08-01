/*
 * Lab7_3.c
 *
 * Created: 4/7/2025
 * Author: joshua
 */ 
#include <avr/io.h>
#include <avr/interrupt.h>
#define F_CPU (2000000)
#define CLK_PRESCA (1024)
#define FRAME_PER_SEC (1) // 1-second period

// Function declaration
void adc_init(void);
void tcc0_init(void);
void led_init(void);
void event_init(void);
void usartd0_init(void);
void usartd0_out_char(char c);
void usartd0_out_string(const char * str);
void output_voltage(int16_t adc_value);

volatile int16_t adc_result; 
volatile uint8_t new_conversion_flag = 0; 

int main(void){

	led_init();
	usartd0_init();
	event_init();  
	tcc0_init(); 
	adc_init();    
	

	sei();
	
	while(1) {
		// cCheck flag
		if(new_conversion_flag) {
			// Clear it
			new_conversion_flag = 0;
			
			// Output the voltage
			output_voltage(adc_result);
		}
	}
}

void tcc0_init(void){
	// Clear the count register
	TCC0.CNT = 0;
	
	// Set the tcc0 period register for 1 second
	uint16_t period = (uint16_t)((F_CPU / CLK_PRESCA) * FRAME_PER_SEC);
	TCC0.PER = period;
	
	// Start the timer with prescaler
	TCC0.CTRLA = TC_CLKSEL_DIV1024_gc;
}

void adc_init(void)
{
	// 12-bit signed, right-adjusted mode
	ADCA.CTRLB = ADC_CONMODE_bm | ADC_RESOLUTION_12BIT_gc;
	
	// 2.5V voltage reference (AREFB) why is it not working now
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

void usartd0_out_string(const char * str)
{
	while(*str) usartd0_out_char(*(str++));
}

// Function to output voltage in format: (+/-)voltage_decimal V (0xvoltage_hex)
void output_voltage(int16_t adc_value)
{
	// Calculate voltage in volts (as a float)
	float voltage = (float)adc_value * 2.5 / 2048.0;
	
	// Sign
	if (voltage >= 0) {
		usartd0_out_char('+');
		} else {
		usartd0_out_char('-');
		voltage = -voltage; 
	}
	
	int16_t int_part = (int16_t)voltage;
	
	int16_t dec_part = (int16_t)(voltage * 100) % 100;
	
	// Output integer part
	char int_str[5]; 
	int idx = 0;
	
	// Convert integer part to string
	if (int_part == 0) {
		int_str[idx++] = '0';
		} else {
		int temp = int_part;
		int digits = 0;
		
		// Count digits
		while (temp > 0) {
			temp /= 10;
			digits++;
		}
		
		// Convert to string (in reverse)
		temp = int_part;
		idx = digits;
		int_str[idx] = '\0';
		
		while (temp > 0) {
			int_str[--idx] = '0' + (temp % 10);
			temp /= 10;
		}
		
		idx = digits;
	}
	int_str[idx] = '\0';
	
	// Output integer part
	usartd0_out_string(int_str);
	
	// Output decimal point
	usartd0_out_char('.');
	
	// Output decimal part (2 digits)
	if (dec_part < 10) {
		usartd0_out_char('0'); // Leading zero
	}
	
	// Convert decimal part to string
	char dec_str[3];
	dec_str[0] = '0' + (dec_part / 10);
	dec_str[1] = '0' + (dec_part % 10);
	dec_str[2] = '\0';
	
	// Output decimal part
	usartd0_out_string(dec_str);
	
	// Output " V (0x"
	usartd0_out_string(" V (0x");
	
	// Output hex
	char hex_str[4];
	uint16_t abs_adc = (adc_value < 0) ? -adc_value : adc_value;
	
	// Convert to hex string 
	for (int i = 2; i >= 0; i--) {
		uint8_t hex_digit = abs_adc & 0xF;
		hex_str[i] = (hex_digit < 10) ? ('0' + hex_digit) : ('A' + hex_digit - 10);
		abs_adc >>= 4;
	}
	hex_str[3] = '\0';
	
	// Output hex value
	usartd0_out_string(hex_str);
	
	// Output closing parenthesis
	usartd0_out_string(")\r\n");
}