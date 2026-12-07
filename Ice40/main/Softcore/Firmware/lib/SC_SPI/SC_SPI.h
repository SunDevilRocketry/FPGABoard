#ifndef SC_SPI_H
#define SC_SPI_H

#include <stdint.h>

#define NCS 0
#define SCLK 2
#define MOSI 4


static volatile uint32_t *const mux_select = (volatile uint32_t *)0x30004000;
static volatile uint32_t *const softcore_spi_addr = (volatile uint32_t *)0x30004100;

uint8_t sel_read();
void sel_reset();
uint8_t sel_imu();
uint8_t sel_baro();
uint8_t sel_flash();

uint8_t sc_spi_ncs_low();
uint8_t sc_spi_ncs_high();
uint8_t sc_spi_transfer(uint8_t tx);

#endif