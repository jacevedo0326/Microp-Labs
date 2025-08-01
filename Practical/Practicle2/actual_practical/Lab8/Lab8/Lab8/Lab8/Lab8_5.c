/*
 * Lab8_4.c
 *
 * Created: 4/16/2025
 * Author: joshua
 */ 

//Includes
#include <avr/io.h>
#include <avr/interrupt.h>  
extern void clock_init(void);

//defines
#define F_CPU (32000000)


// Sine wave lookup table with 256 points (using the working code's values)
uint16_t sinewave[256] = {
    0x800, 0x832, 0x864, 0x897, 0x8c9, 0x8fb, 0x92d, 0x95e,
    0x990, 0x9c1, 0x9f2, 0xa22, 0xa53, 0xa82, 0xab2, 0xae1,
    0xb10, 0xb3e, 0xb6c, 0xb99, 0xbc5, 0xbf1, 0xc1d, 0xc48,
    0xc72, 0xc9b, 0xcc4, 0xcec, 0xd13, 0xd3a, 0xd5f, 0xd84,
    0xda8, 0xdcb, 0xded, 0xe0f, 0xe2f, 0xe4f, 0xe6d, 0xe8a,
    0xea7, 0xec2, 0xedd, 0xef6, 0xf0e, 0xf25, 0xf3b, 0xf50,
    0xf64, 0xf77, 0xf88, 0xf99, 0xfa8, 0xfb6, 0xfc3, 0xfce,
    0xfd9, 0xfe2, 0xfea, 0xff1, 0xff6, 0xffa, 0xffe, 0xfff,
    0x1000, 0xfff, 0xffe, 0xffa, 0xff6, 0xff1, 0xfea, 0xfe2,
    0xfd9, 0xfce, 0xfc3, 0xfb6, 0xfa8, 0xf99, 0xf88, 0xf77,
    0xf64, 0xf50, 0xf3b, 0xf25, 0xf0e, 0xef6, 0xedd, 0xec2,
    0xea7, 0xe8a, 0xe6d, 0xe4f, 0xe2f, 0xe0f, 0xded, 0xdcb,
    0xda8, 0xd84, 0xd5f, 0xd3a, 0xd13, 0xcec, 0xcc4, 0xc9b,
    0xc72, 0xc48, 0xc1d, 0xbf1, 0xbc5, 0xb99, 0xb6c, 0xb3e,
    0xb10, 0xae1, 0xab2, 0xa82, 0xa53, 0xa22, 0x9f2, 0x9c1,
    0x990, 0x95e, 0x92d, 0x8fb, 0x8c9, 0x897, 0x864, 0x832,
    0x800, 0x7ce, 0x79c, 0x769, 0x737, 0x705, 0x6d3, 0x6a2,
    0x670, 0x63f, 0x60e, 0x5de, 0x5ad, 0x57e, 0x54e, 0x51f,
    0x4f0, 0x4c2, 0x494, 0x467, 0x43b, 0x40f, 0x3e3, 0x3b8,
    0x38e, 0x365, 0x33c, 0x314, 0x2ed, 0x2c6, 0x2a1, 0x27c,
    0x258, 0x235, 0x213, 0x1f1, 0x1d1, 0x1b1, 0x193, 0x176,
    0x159, 0x13e, 0x123, 0x10a, 0xf2, 0xdb, 0xc5, 0xb0,
    0x9c, 0x89, 0x78, 0x67, 0x58, 0x4a, 0x3d, 0x32,
    0x27, 0x1e, 0x16, 0xf, 0xa, 0x6, 0x2, 0x1,
    0x0, 0x1, 0x2, 0x6, 0xa, 0xf, 0x16, 0x1e,
    0x27, 0x32, 0x3d, 0x4a, 0x58, 0x67, 0x78, 0x89,
    0x9c, 0xb0, 0xc5, 0xdb, 0xf2, 0x10a, 0x123, 0x13e,
    0x159, 0x176, 0x193, 0x1b1, 0x1d1, 0x1f1, 0x213, 0x235,
    0x258, 0x27c, 0x2a1, 0x2c6, 0x2ed, 0x314, 0x33c, 0x365,
    0x38e, 0x3b8, 0x3e3, 0x40f, 0x43b, 0x467, 0x494, 0x4c2,
    0x4f0, 0x51f, 0x54e, 0x57e, 0x5ad, 0x5de, 0x60e, 0x63f,
    0x670, 0x6a2, 0x6d3, 0x705, 0x737, 0x769, 0x79c, 0x7ce,
};

uint16_t decaywave[256] = {
    0xfff, 0xfc0, 0xf81, 0xf43, 0xf07, 0xecb, 0xe91, 0xe57,
    0xe1e, 0xde6, 0xdaf, 0xd78, 0xd43, 0xd0e, 0xcda, 0xca7,
    0xc75, 0xc44, 0xc13, 0xbe3, 0xbb4, 0xb86, 0xb58, 0xb2b,
    0xafe, 0xad3, 0xaa8, 0xa7e, 0xa54, 0xa2b, 0xa03, 0x9db,
    0x9b4, 0x98d, 0x967, 0x942, 0x91d, 0x8f9, 0x8d5, 0x8b2,
    0x890, 0x86e, 0x84c, 0x82c, 0x80b, 0x7eb, 0x7cc, 0x7ad,
    0x78e, 0x770, 0x753, 0x736, 0x719, 0x6fd, 0x6e1, 0x6c6,
    0x6ab, 0x691, 0x677, 0x65d, 0x644, 0x62b, 0x612, 0x5fa,
    0x5e2, 0x5cb, 0x5b4, 0x59d, 0x587, 0x571, 0x55c, 0x546,
    0x531, 0x51d, 0x509, 0x4f5, 0x4e1, 0x4ce, 0x4ba, 0x4a8,
    0x495, 0x483, 0x471, 0x460, 0x44e, 0x43d, 0x42c, 0x41c,
    0x40b, 0x3fb, 0x3ec, 0x3dc, 0x3cd, 0x3be, 0x3af, 0x3a0,
    0x392, 0x384, 0x376, 0x368, 0x35a, 0x34d, 0x340, 0x333,
    0x326, 0x31a, 0x30e, 0x301, 0x2f5, 0x2ea, 0x2de, 0x2d3,
    0x2c8, 0x2bd, 0x2b2, 0x2a7, 0x29c, 0x292, 0x288, 0x27e,
    0x274, 0x26a, 0x261, 0x257, 0x24e, 0x245, 0x23c, 0x233,
    0x22a, 0x222, 0x219, 0x211, 0x209, 0x201, 0x1f9, 0x1f1,
    0x1e9, 0x1e1, 0x1da, 0x1d3, 0x1cb, 0x1c4, 0x1bd, 0x1b6,
    0x1b0, 0x1a9, 0x1a2, 0x19c, 0x195, 0x18f, 0x189, 0x183,
    0x17d, 0x177, 0x171, 0x16b, 0x166, 0x160, 0x15b, 0x155,
    0x150, 0x14b, 0x146, 0x141, 0x13c, 0x137, 0x132, 0x12d,
    0x129, 0x124, 0x120, 0x11b, 0x117, 0x112, 0x10e, 0x10a,
    0x106, 0x102, 0xfe, 0xfa, 0xf6, 0xf2, 0xee, 0xeb,
    0xe7, 0xe3, 0xe0, 0xdc, 0xd9, 0xd6, 0xd2, 0xcf,
    0xcc, 0xc9, 0xc6, 0xc3, 0xc0, 0xbd, 0xba, 0xb7,
    0xb4, 0xb1, 0xae, 0xac, 0xa9, 0xa6, 0xa4, 0xa1,
    0x9f, 0x9c, 0x9a, 0x98, 0x95, 0x93, 0x91, 0x8e,
    0x8c, 0x8a, 0x88, 0x86, 0x84, 0x82, 0x80, 0x7e,
    0x7c, 0x7a, 0x78, 0x76, 0x74, 0x72, 0x71, 0x6f,
    0x6d, 0x6b, 0x6a, 0x68, 0x67, 0x65, 0x63, 0x62,
    0x60, 0x5f, 0x5d, 0x5c, 0x5a, 0x59, 0x58, 0x56,
    0x55, 0x54, 0x52, 0x51, 0x50, 0x4f, 0x4d, 0x4c,
};

// Buffer used by DMA 
uint16_t sine[256];

// Globals
char current_input;
volatile uint8_t using_decay = 0;  

// Function prototypes
void dac_init(void);
void tcc0_init(void);
void tcc1_init(void);
void event_init(void);
void dma_init(void);
void pin_setup(void);
void usartd0_init(void);
void update_waveform(void);

// Function to update the waveform buffer
void update_waveform(void) {
    // Copy the appropriate waveform to the sine buffer
    for (int i = 0; i < 256; i++) {
        if (using_decay) {
            sine[i] = decaywave[i];
        } else {
            sine[i] = sinewave[i];
        }
    }
}

int main(void)
{
    // Initialize system clock to 32MHz
    clock_init();
    
    // Initialize the sine buffer with the normal sine wave
    update_waveform();
    
    // Set up pins first
    pin_setup();
    
    // Initialize peripherals
    dac_init();
    tcc0_init();
    tcc1_init();
    event_init();
    dma_init();
    usartd0_init();
    
    // Enable low-level interrupts in the PMIC
    PMIC.CTRL |= PMIC_LOLVLEN_bm;
    
    // Enable global interrupts
    sei();
    

    while(1){
  
    }
}

void dac_init(void) {
    // Use AREFB as reference with right-adjusted data
    DACA.CTRLC = DAC_REFSEL_AREFB_gc;
    
    // Single channel mode (only channel 1)
    // Enable event triggering for channel 1
    DACA.CTRLB = DAC_CHSEL_SINGLE1_gc | DAC_CH1TRIG_bm;
    
    // Configure DAC to convert on event channel 0
    DACA.EVCTRL = DAC_EVSEL_0_gc;
    
    // Enable channel 1 and the DAC module
    DACA.CTRLA = DAC_CH1EN_bm | DAC_ENABLE_bm;
}

void tcc0_init(void) {
    // Clear count register
    TCC0.CNT = 0;
    
    // Initialize with timer stopped
    TCC0.CTRLA = TC_CLKSEL_OFF_gc;
    
}
// For key press
void tcc1_init(void) {
    // Clear count register
    TCC1.CNT = 0;
    
    TCC1.PER = 10000;
    
    // Enable overflow interrupt
    TCC1.INTCTRLA = TC_OVFINTLVL_LO_gc;
    
    // Start with timer off
    TCC1.CTRLA = TC_CLKSEL_OFF_gc;
    
    // Clear any pending overflow flag
    TCC1.INTFLAGS = TC1_OVFIF_bm;
}

void event_init(void) {
    // Configure Event Channel 0 to use TCC0 overflow as event source
    EVSYS.CH0MUX = EVSYS_CHMUX_TCC0_OVF_gc;
}

void dma_init(void) {
    // Reset entire DMA peripheral
    DMA.CTRL |= DMA_RESET_bm;
    
    // Configure DMA for 2-byte bursts
    DMA.CH0.CTRLA = DMA_CH_SINGLE_bm | DMA_CH_BURSTLEN_2BYTE_gc | DMA_CH_REPEAT_bm;
    
    // Configure address control
    DMA.CH0.ADDRCTRL = DMA_CH_SRCRELOAD_BLOCK_gc | DMA_CH_SRCDIR_INC_gc | 
                      DMA_CH_DESTRELOAD_BURST_gc | DMA_CH_DESTDIR_INC_gc;
    
    // Set trigger source to DAC channel 1
    DMA.CH0.TRIGSRC = DMA_CH_TRIGSRC_DACA_CH1_gc;
    
    // Set transfer count (256 16-bit values = 512 bytes)
    DMA.CH0.TRFCNT = (uint16_t)(sizeof(sine));
    
    // Source address: sine table
    DMA.CH0.SRCADDR0 = (uint8_t)((uintptr_t)sine);
    DMA.CH0.SRCADDR1 = (uint8_t)(((uintptr_t)sine) >> 8);
    DMA.CH0.SRCADDR2 = (uint8_t)(((uint32_t)((uintptr_t)sine)) >> 16);
    
    // Destination address: DAC channel 1 data register
    DMA.CH0.DESTADDR0 = (uint8_t)((uintptr_t)&DACA.CH1DATA);
    DMA.CH0.DESTADDR1 = (uint8_t)(((uintptr_t)&DACA.CH1DATA) >> 8);
    DMA.CH0.DESTADDR2 = (uint8_t)(((uint32_t)((uintptr_t)&DACA.CH1DATA)) >> 16);
    
    // Enable DMA channel 0
    DMA.CH0.CTRLA |= DMA_CH_ENABLE_bm;
    
    // Enable DMA controller
    DMA.CTRL |= DMA_ENABLE_bm;
}

void pin_setup(void){
    // Set up the shutdown pin for the audio amplifier - PC7
    // Drive shutdown pin high to prevent shutdown
    PORTC.OUTSET = PIN7_bm;
    PORTC.DIRSET = PIN7_bm;
    
    // Make speaker pin an output
    PORTA.OUTSET = PIN3_bm;
    PORTA.DIRSET = PIN3_bm;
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
}

// ISR for Timer/Counter 1 Overflow - handles stopping the tone after 0.5 seconds
ISR(TCC1_OVF_vect)
{
    // Stop both timers
    TCC1.CTRLA = TC_CLKSEL_OFF_gc;
    TCC0.CTRLA = TC_CLKSEL_OFF_gc;
    
    // Reset timer counter
    TCC1.CNT = 0;
    
    // Clear the interrupt flag - this is crucial!
    TCC1.INTFLAGS = TC1_OVFIF_bm;
}

// ISR for USART receive - handles key presses and starts playback
ISR(USARTD0_RXC_vect)
{
    // Read the received character
    char received_char = USARTD0.DATA;
    
    // Echo the character back to confirm reception
    while(!(USARTD0.STATUS & USART_DREIF_bm));
    USARTD0.DATA = received_char;
    
    // Special case for waveform toggle
    if (received_char == 'S') {
        // Toggle between waveforms
        using_decay = !using_decay;
        
        // Update the waveform buffer
        update_waveform();
       
        
        return; // Exit ISR early
    }
    
    // Stop timer
    TCC0.CTRLA = TC_CLKSEL_OFF_gc;
    TCC1.CTRLA = TC_CLKSEL_OFF_gc;
    
    // Reset both timers 
    TCC0.CNT = 0;
    TCC1.CNT = 0;
    
    // Clear any pending interrupt flags
    TCC1.INTFLAGS = TC1_OVFIF_bm;
    
    // Process command based on the received character
    switch(received_char) {
        case 'E':  // C6
            TCC0.PER = 121;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case '4':  // C#6/Db6
            TCC0.PER = 115;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case 'R':  // D6
            TCC0.PER = 108;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case '5':  // D#6/Eb6
            TCC0.PER = 99;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case 'T':  // E6
            TCC0.PER = 96;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case 'Y':  // F6
            TCC0.PER = 90;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case '7':  // F#6/Gb6
            TCC0.PER = 87;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case 'U':  // G6
            TCC0.PER = 81;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case '8':  // G#6/Ab6
            TCC0.PER = 76;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case 'I':  // A6
            TCC0.PER = 71;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case '9':  // A#6/Bb6
            TCC0.PER = 67;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case 'O':  // B6
            TCC0.PER = 63;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        case 'P':  // C7
            TCC0.PER = 60;
            TCC0.CTRLA = TC_CLKSEL_DIV1_gc;
            TCC1.CTRLA = TC_CLKSEL_DIV1024_gc;
            break;
            
        default:
            // Any other character
            TCC0.CTRLA = TC_CLKSEL_OFF_gc;
            TCC1.CTRLA = TC_CLKSEL_OFF_gc;
            break;
    }
}