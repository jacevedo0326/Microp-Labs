/*
 * Lab6.c
 *
 * Created: 3/20/2025 11:05:58 AM
 * Author : Joshua
 */ 
/*
#include <avr/io.h>
#include "spi.h"


int main(void)
{
	//Find what IMU I have
    spi_init();
    while (1) 
    {
		PORTF.OUTCLR = SS_bm;
		spi_write(0xA8);
		PORTF.OUTSET = SS_bm;
		spi_read();
    }
}

*/