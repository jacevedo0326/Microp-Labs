/*------------------------------------------------------------------------------
  lsm6dsl.c --
  
  Description:
    Brief description of file.
	  
	  Extended description, if appropriate.
  
  Author(s):
  Last modified by: Dr. Eric M. Schwartz
  Last modified on: 9 Mar 2025
------------------------------------------------------------------------------*/

/********************************DEPENDENCIES**********************************/

#include <avr/io.h>
#include "lsm6dsl.h"
#include "lsm6dsl_registers.h"
#include "spi.h"

/*****************************END OF DEPENDENCIES******************************/


/*****************************FUNCTION DEFINITIONS*****************************/

/* LSM_WRITE:
Writes a single byte of data, `data`, to the address `reg_addr`, which is
meant to be associated with an LSM register.
*/
void LSM_write(uint8_t reg_addr, uint8_t data){
	PORTF.OUTCLR = SS_bm; // Make the slave select low to enable the IMU
	// Send first byte which says we are writing and which address
	spi_write(reg_addr & ~LSM6DSL_SPI_READ_STROBE_bm);	//I don't think I'm doing this right
	//The second byte we send is the actual data
	spi_write(data);
	PORTF.OUTSET = SS_bm;// Disable IMU
}

/* LSM_read:
Returns a single byte of data from an LSM register associated with the address
`reg_addr`.
*/
uint8_t LSM_read(uint8_t reg_addr){
	PORTF.OUTCLR = SS_bm; // Make the slave select high. Why do we do this?
	// Send first byte which says we are reading and which address
	spi_write(reg_addr | LSM6DSL_SPI_READ_STROBE_bm);
	//Read the data at that adress
	uint8_t data = spi_read();
	
	PORTF.OUTSET = SS_bm;// Disable IMU
	
	return data;
	
}

/***************************END OF FUNCTION DEFINITIONS************************/