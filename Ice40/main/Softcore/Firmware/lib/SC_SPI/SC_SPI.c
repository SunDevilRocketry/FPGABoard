#include "SC_SPI.h"
#include <stdint.h>


uint8_t sel_read() {
    return *mux_select;
}

void sel_reset() {
    *mux_select = 0;
}

uint8_t sel_imu() {
    sel_reset();
    *mux_select = 4;
    return sel_read() == 0x04;
}

uint8_t sel_baro() {
    sel_reset();
    *mux_select = 2;
    return sel_read() == 0x02;
}

uint8_t sel_flash() {
    sel_reset();
    *mux_select = 1;
    return sel_read() == 0x01;
}


uint8_t sc_spi_ncs_low() {
    *softcore_spi_addr = 0;
}

uint8_t sc_spi_ncs_high() {
    *softcore_spi_addr = SCLK;
}

uint8_t sc_spi_transfer(uint8_t tx) {
    uint8_t rx = 0;
    for (int i = 0; i < 8; i++){
        uint32_t msg = (tx & 0x80) ? MOSI : 0;
        tx <<= 1;
        *softcore_spi_addr = msg;
        *softcore_spi_addr = msg | SCLK;
        rx = (rx << 1) | ((*softcore_spi_addr >> 2) & 1);
    }
    *softcore_spi_addr = 0;
    return rx;
}