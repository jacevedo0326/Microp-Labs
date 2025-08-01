/*
 * Lab6_3.c
 *
 * Created: 3/22/2025 1:14:09 PM
 *  Author: Joshua
 */ 
#include <avr/io.h>
#include "spi.h"
#include "lsm6dsl.h"
#include "lsm6dsl_registers.h"
//#include "lsm6dsl_registers.h"


int main(void)
{
	//Find what IMU I have
	spi_init();
	uint8_t who = LSM_read(WHO_AM_I);
	
	while (1){
	uint8_t count = 1;
	count = count + 1;
	}
}