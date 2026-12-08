module spimaster_flash(
    input logic clk, reset, enable, ready,
    input logic [255:0] data,
    input logic [15:0] addr_start,

    input logic flash_miso,

    output logic busy,

    output logic flash_mosi, flash_ncs, flash_clk

);

    typedef enum logic [1:0] {
        IDLE, WRITE_EN, WRITE, CHECK
    } spi_state;

    logic [1:0] state, next_state;
    logic [23:0] addr;

    assign addr = {(addr_start + addr_inc), 8'd0};
    assign busy = (state != IDLE) || (hit);

    counter_stop #(16) addr_counter (.clk(ready), .reset(reset), .enable(enable & !hit), .hit(hit), .count(addr_inc));

    always_comb begin
        case (state)
            IDLE:        next_state = ready ? WRITE_EN : IDLE;
            WRITE_EN:    next_state = write_en_done ? WRITE : WRITE_EN;
            WRITE:       next_state = write_done ? CHECK : WRITE_EN;
            CHECK:       next_state = (check_busy[0] == 0) ? IDLE : CHECK;
        endcase
    end

    spimaster_new #() spi_write_enable (
        .clk(clk), .reset(reset), .start(state == WRITE_EN), .addr(8'h06), 
        .MISO(write_en_miso), .busy(write_en_busy), .done(write_en_done),
        .rdata(write_en_dummy), .SCLK(write_en_sclk), .NCS(write_en_ncs),
        .MOSI(write_en_mosi)
    );

    spimaster_new #() spi_write (
        .clk(clk), .reset(reset), .start(state == WRITE), .addr(8'h06), 
        .MISO(write_miso), .busy(write_busy), .done(write_done),
        .rdata(write_dummy), .SCLK(write_sclk), .NCS(write_ncs),
        .MOSI(write_mosi)
    );

    spimaster_new #(1) spi_check (
        .clk(clk), .reset(reset), .start(state == CHECK), .addr(8'h05), 
        .MISO(check_miso), .busy(check_busy), .done(check_done),
        .rdata(check_rdata), .SCLK(check_sclk), .NCS(check_ncs),
        .MOSI(write_mosi)
    );
endmodule

/*
module spimaster_new #(
    parameter int CLK_HZ = 12_000_000, // 12 MHz
    parameter int CLK_DIV = 4, // SCLK = CLK_HZ / (2*CLK_DIV)
    parameter int N_BYTES = 1, // bytes to read after address byte
    parameter bit CPOL = 1'b0, // 0: mode 0, 1: mode 1

    parameter int F_SCLK_MAX_HZ = 12_000_000, // BMP581 max SCLK freq 
    parameter int T_CS_SETUP_NS = 40,         // NCS fall, first SCLK edge
    parameter int T_CS_HOLD_NS = 40,          // last SCLK rising edge
    parameter int T_CS_IDLE_NS = 80,          // NCS high time between transactions
    parameter real T_SCLK_MIN_NS = 45,        // min SCLK high/low pulse width 
    parameter real T_SDO_NS = 27.8,           // SCLK fall -> SDO valid 
    parameter real T_BOARD_NS = 15.0          //  
)
// Ports
(   
    input logic clk, reset, 
    input logic start, input logic [6:0] addr,
    input logic MISO,

    output logic busy,
    output logic done, output logic [8*N_BYTES-1:0] rdata, 
    // first byte read will be rdata[8*N_BYTES-1:0 -: 8]

    output logic SCLK, NCS, MOSI
);
*/