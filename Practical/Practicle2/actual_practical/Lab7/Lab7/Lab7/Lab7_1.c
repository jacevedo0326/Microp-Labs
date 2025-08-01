/*
 * Lab7_1.c
 *
 * Created: 4/7/2025
 * Author: joshua
 */ 
#include <avr/io.h>

// Function declaration
void adc_init(void);

int main(void)
{
    // Initialize ADC
    adc_init();
    
    while (1)
    {
        // Start the conversion
        ADCA.CH0.CTRL |= ADC_CH_START_bm;
        
        // Wait for conversion to complete
        while(!(ADCA.CH0.INTFLAGS & ADC_CH_CHIF_bm));
        
        // Read 12-bit signed result
        int16_t temp = ADCA.CH0.RES;  // Full 16-bit result register
        
        // Clear the interrupt flag
        ADCA.CH0.INTFLAGS = ADC_CH_CHIF_bm;
        
    }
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
    
    // Set CDS+ to PIN1 and CDS- to PIN6
    ADCA.CH0.MUXCTRL = ADC_CH_MUXPOS_PIN1_gc | ADC_CH_MUXNEG_PIN6_gc;
    
    // Enable ADC after all configurations are complete
    ADCA.CTRLA = ADC_ENABLE_bm;
}