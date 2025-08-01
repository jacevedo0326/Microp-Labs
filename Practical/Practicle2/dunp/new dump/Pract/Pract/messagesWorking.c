/*
 * lab6_4.c
 *
 * Created: 3/24/2025 3:04:40 PM
 *  Author: Joshua Acevedo
 */ 
#include <avr/io.h>
#include <avr/interrupt.h>
#include "spi.h"
#include "lsm6dsl.h"
#include "lsm6dsl_registers.h"
#include "usart.h"

// Function Declarations
void LSM_init();
void interrupt_init();

//Global

// Create an instance of the struct
lsm6dsl_data_raw_t sensor_data_raw;
// Set up pointer to the struct
uint8_t *xl_ptr = (uint8_t *)&sensor_data_raw;

volatile uint8_t accel_flag = 0;
	
int main(void)
{


	// Inits
	spi_init();
	LSM_init();
	usartd0_init();
	interrupt_init();
/*	
	while(1) {
		usartd0_out_char(1);
		// Add a delay if you have a delay library available
		for(volatile uint32_t i = 0; i < 100000; i++); // Simple delay
	}
*/


	
	while(1){

		while(accel_flag){
				sensor_data_raw.accel_x_low = LSM_read(OUTX_L_XL);
				sensor_data_raw.accel_x_high = LSM_read(OUTX_H_XL);
				sensor_data_raw.accel_y_low = LSM_read(OUTY_L_XL);
				sensor_data_raw.accel_y_high = LSM_read(OUTY_H_XL);
				sensor_data_raw.accel_z_low = LSM_read(OUTZ_L_XL);
				sensor_data_raw.accel_z_high = LSM_read(OUTZ_H_XL);
				accel_flag = 0;
			}
			int16_t xdata = (int16_t)(sensor_data_raw.accel_x_low | (sensor_data_raw.accel_x_high << 8));
			int16_t ydata = (int16_t)(sensor_data_raw.accel_y_low | (sensor_data_raw.accel_y_high << 8));
			int16_t zdata = (int16_t)(sensor_data_raw.accel_z_low | (sensor_data_raw.accel_z_high << 8));
			//If flat on the table so Z is about 16536 then output 1.3V to putty
			if(zdata > 1000){
				usartd0_out_string("Flat On Table (1.3)V");
				usartd0_out_string("\r\n");
			}
			if(xdata > 1000){
				usartd0_out_string("OMB pins on top (0.7)V");
				usartd0_out_string("\r\n");
			}
			if(ydata < -1000){
				usartd0_out_string("USB on top (2.1V)");
				usartd0_out_string("\r\n");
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