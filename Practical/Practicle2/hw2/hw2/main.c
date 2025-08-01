#include <avr/io.h>

// Clock constants
#define F_CPU 2000000
#define CLK_PRE 64
#define NUM 11
#define DENOM 250

// Bit masks for tactile switches
#define S1_SLB_bm (0x01<<2)
#define S2_SLB_bm (0x01<<3)
#define S2_MB_bm (0x01<<1)

// Bit positions for tactile switches
#define S1_SLB_bp 2
#define S2_SLB_bp 3
#define S2_MB_bp 1

// Bit positions & bit masks for PWM LEDs
#define RED_bm (0x01<<4)
#define BLUE_bm (0x01<<6)
#define GREEN_bm (0x01<<5)
#define RED_bp 4
#define GREEN_bp 5
#define BLUE_bp 6

void IO_INIT(void);
void INIT_TCC0_PWM(void);
void RED_PWM(void);
void GREEN_PWM(void);
void BLUE_PWM(void);

int main(void) {
	uint8_t dip_value;
	
	// Initialize I/O
	IO_INIT();
	
	// Initialize PWM
	INIT_TCC0_PWM();
	
	while (1) {
		// Check if buttons are pressed. Read ports F and E
		uint8_t portf_value = PORTF.IN;
		uint8_t porte_value = PORTE.IN;
		uint8_t porta_value = PORTA.IN;
		PORTC.OUT = porta_value;
		
		if (!(portf_value & S1_SLB_bm)) {
			RED_PWM();    // Call subroutine for red LED
		}
		
		if (!(portf_value & S2_SLB_bm)) {
			BLUE_PWM();   // Call subroutine for blue LED
		}
		
		if (!(porte_value & S2_MB_bm)) {
			GREEN_PWM();  // Call subroutine for green LED
		}
	}
}

void IO_INIT(void) {
	// Initialize outputs (LEDs, scope pins)
	PORTC.DIR = 0xFF;  // SLB LEDs
	PORTJ.DIR = 0xFF;  // Scope pins
	
	PORTD.DIR = (1<<4) | (1<<5) | (1<<6);  // PWM LEDs
	
	// Remap PORTD
	PORTD.REMAP = (1<<0) | (1<<1) | (1<<2);
	
	// Initialize inputs (DIP switches, buttons)
	PORTA.DIR = 0;  // DIP switches
	PORTF.DIR = 0;  // SLB Buttons
	PORTE.DIR = 0;  // MB Buttons
}

void INIT_TCC0_PWM(void) {
	// Set the period of the PWM (Max period = 0xFF for 8-bit resolution)
	TCD0.PER = 0xFF;
	
	// Set TCD0 to Frequency Control mode with CC channels enabled
	TCD0.CTRLB = TC_WGMODE_SS_gc | TC0_CCAEN_bm | TC0_CCBEN_bm | TC0_CCCEN_bm;
	
	// Start the TC by selecting a clock source and prescaler
	TCD0.CTRLA = TC_CLKSEL_DIV64_gc;
	
	// Set default duty cycles
	TCD0.CCA = 0x00;
	TCD0.CCB = 0x00;
	TCD0.CCC = 0x00;
	
	// Invert output pins
	PORTD.PIN4CTRL = PORT_INVEN_bm;
	PORTD.PIN5CTRL = PORT_INVEN_bm;
	PORTD.PIN6CTRL = PORT_INVEN_bm;
}

void RED_PWM(void) {
	uint8_t duty_cycle = ~PORTA.IN;  // Read DIP switch value and complement (active low)
	TCD0.CCA = duty_cycle;  // Set duty cycle
}

void GREEN_PWM(void) {
	uint8_t duty_cycle = ~PORTA.IN;  // Read DIP switch value and complement (active low)
	TCD0.CCB = duty_cycle;  // Set duty cycle
}

void BLUE_PWM(void) {
	uint8_t duty_cycle = ~PORTA.IN;  // Read DIP switch value and complement (active low)
	TCD0.CCC = duty_cycle;  // Set duty cycle
}