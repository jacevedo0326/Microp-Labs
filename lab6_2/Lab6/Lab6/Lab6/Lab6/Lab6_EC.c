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
				sensor_data_raw.gyro_x_low = LSM_read(OUTX_L_G);
				sensor_data_raw.gyro_x_high = LSM_read(OUTX_H_G);
				sensor_data_raw.gyro_y_low = LSM_read(OUTY_L_G);
				sensor_data_raw.gyro_y_high = LSM_read(OUTY_H_G);
				sensor_data_raw.gyro_z_low = LSM_read(OUTZ_L_G);
				sensor_data_raw.gyro_z_high = LSM_read(OUTZ_H_G);
				for (int i = 0; i < 6; i++){
					uint8_t transmit_value = *(xl_ptr++ + 6);
					usartd0_out_char(transmit_value);
			}
			xl_ptr = (uint8_t *)&sensor_data_raw;
			accel_flag = 0;
		}
	}
}

void LSM_init(){
	
	// Reset the IMU (ctrl3_c register)
	LSM_write(CTRL3_C, 0b100001);
	// Specify what the gyroscope should do
	LSM_write(CTRL2_G, 0b01010000);
	// This causes an I/O port interrupt (int1_ctrl register)
	LSM_write(INT1_CTRL,0x02);
}

void interrupt_init(){
	accel_flag = 0;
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