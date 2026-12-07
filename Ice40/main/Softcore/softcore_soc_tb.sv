// Clocks the SoC and records the bus.

`timescale 1ns/1ps

module softcore_soc_tb;
    wire [2:0] leds;
    reg clk = 1'b0;

    wire cs;
    wire sck;
    wire mosi;
    wire miso;
    wire uart_rx, uart_tx;

    logic imu_sck, imu_ncs, imu_mosi, imu_miso;
    logic baro_sck, baro_ncs, baro_mosi, baro_miso;
    logic flash_sck, flash_ncs, flash_mosi, flash_miso;


    spiflash flash (
        .csb(cs),
        .clk(sck),
        .io0(mosi),
        .io1(miso),
        .io2(),
        .io3()
    );

    softcore_soc dut(
        .clk(clk),
        .leds(leds),
        .spi_ssn(cs),
        .spi_sck(sck),
        .spi_mosi(mosi),
        .spi_miso(miso),
        .uart_rx(1'b1),
        .uart_tx(uart_tx),
        .baro_miso(baro_miso),
        .baro_mosi(baro_mosi),
        .baro_ncs(baro_ncs),
        .baro_sck(baro_sck),
        .imu_miso(imu_miso),
        .imu_mosi(imu_mosi),
        .imu_ncs(imu_ncs),
        .imu_sck(imu_sck),
        .flash_miso(flash_miso),
        .flash_mosi(flash_mosi),
        .flash_ncs(flash_ncs),
        .flash_sck(flash_sck)
        );

    always #5 clk = ~clk; // 100 MHz, not 12.

    initial begin
        $dumpvars(0, softcore_soc_tb); #350000;
        $finish;   
    end

    always @(posedge clk)
        if (dut.mem_valid && dut.mem_ready && |dut.mem_wstrb)
            $display("store addr=%h data=%h", dut.mem_addr, dut.mem_wdata);
endmodule