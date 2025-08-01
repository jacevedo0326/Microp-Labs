/*
 * Lab7_2.c
 *
 * Created: 4/7/2025
 * Author: joshua
 */ 
#include <avr/io.h>
#include <avr/interrupt.h>

#define F_CPU (2000000) 
#define CLK_PREsca (1024) 
#define FRAME_PER_A (0.227) 

// Function declaration
void adc_init(void);
void tcc0_init(void);
void led_init(void);
void event_init(void);

volatile int16_t adc_result; 

int main(void){
	led_init();
	event_init(); 
	tcc0_init();  
	adc_init();    
	
	
	sei();
	
	while(1) {
		// Main loop for isr stuff
	}
}

void tcc0_init(void){
	// Clear the count register
	TCC0.CNT = 0;
	
	// Calculate period for 0.227s overflow
	// Using integer math to avoid floating point issues
	uint16_t period = (uint16_t)((F_CPU / CLK_PREsca) * FRAME_PER_A);
	TCC0.PER = period;
	
	// Start the timer with prescaler 1024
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
	// Set BLUE_PWM LED pin as output
	PORTD.DIRSET = PIN6_bm;
	
	// Initial state of LED (on) so first toggle will turn it off
	PORTD.OUTSET = PIN6_bm;
}

void event_init(void){
	// Event Channel 0 using TCC0 overflow
	EVSYS.CH0MUX = EVSYS_CHMUX_TCC0_OVF_gc;
}

ISR(ADCA_CH0_vect) {
	// Read the ADC result
	adc_result = ADCA.CH0.RES;
	
	asm volatile("nop");
	// Toggle the BLUE LED
	PORTD.OUTTGL = PIN6_bm;
}