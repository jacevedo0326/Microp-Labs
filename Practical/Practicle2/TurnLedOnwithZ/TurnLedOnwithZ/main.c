/*
 * TurnLedOnwithZ.c
 *
 * Created: 4/23/2025 12:32:56 PM
 * Author : Joshua
 */ 
#include <avr/io.h>
#include <avr/interrupt.h>
#include "spi.h"
#include "lsm6dsl.h"
#include "lsm6dsl_registers.h"
#include "usart.h"

//Function decelerations
void LSM_init();
void interrupt_init();
void led_init();
// Create an instance of the struct
lsm6dsl_data_raw_t sensor_data_raw;
volatile uint8_t accel_flag = 0;
volatile uint16_t zdata = 0; // Declare zdata as a global volatile variable

int main(void)
{
    // Inits
    spi_init();
    LSM_init();
    usartd0_init();
    interrupt_init();
    led_init();
    while(1){
        while(accel_flag){
            sensor_data_raw.accel_z_low = LSM_read(OUTZ_L_XL);
            sensor_data_raw.accel_z_high = LSM_read(OUTZ_H_XL);
            zdata = (int16_t)(sensor_data_raw.accel_z_low | (sensor_data_raw.accel_z_high << 8));
			if(zdata < 16546 ){
				PORTD.OUTSET = PIN4_bm;
				PORTD.OUTCLR = PIN5_bm;
			}else{
				PORTD.OUTSET = PIN5_bm;
				PORTD.OUTCLR = PIN4_bm;
			}
            accel_flag = 0;
        }
    }
}

void LSM_init(){
    
    // Reset the IMU (ctrl3_c register)
    LSM_write(CTRL3_C, 0b100001);
    // Specify what the accelerometer should do (CTRL9_XL register)
    LSM_write(CTRL9_XL, 0b11110000);
    // Set the scale of the measurement for preciseness and inclusion (Ctrl1_xl register)
    // Figure out what the output data rate is
    LSM_write(CTRL1_XL, 0b01010000); // What do we do for the ones that are dont cares (bits 0 and 1)?
    // This causes an I/O port interrupt (int1_ctrl register)
    LSM_write(INT1_CTRL,0x01);
}

void interrupt_init(){
    uint8_t interrupt_pin = 0b01000000;
    PORTC.INT0MASK = interrupt_pin;
    
    PORTC.DIRCLR = interrupt_pin;
    
    PORTC.INTCTRL = PMIC_MEDLVLEX_bm;
    
    PORTC.PIN6CTRL = 0b01000011;
    
    PMIC.CTRL = PMIC_MEDLVLEN_bm;
    
    sei();
}

ISR(PORTC_INT0_vect){
    accel_flag = 1;
}
void led_init(void){
	PORTD.DIRSET = PIN4_bm|PIN5_bm;  // Make blue light an output
	PORTD.OUTSET = PIN4_bm|PIN5_bm;  // blue light starts off
}
