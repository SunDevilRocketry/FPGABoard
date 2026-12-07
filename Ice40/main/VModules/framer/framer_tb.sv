`timescale 1ns/1ps

module framer_tb ();

    logic [255:0] datain, dataout;
    logic [2:0] state;
    logic enable, reset, clk, ready;


    framer #(.CLK_HZ(10000), .FAST_RATE(100), .SLOW_RATE(50)) DUT (.datain(datain), .state(state), .enable(enable), .reset(reset), .clk(clk), .ready(ready), .dataout(dataout));

    counter #(64) TEST (.clk(clk), .reset(reset), .enable(enable), .count(datain));
    
    task waiting;
        input int delay;
        begin
            repeat (delay)
                #5 clk = ~clk;
        end
    endtask

    initial begin
        $dumpvars(0, framer_tb);
        $monitor("dataout: %d, state: %d, ready: %d", dataout, state, ready);
        state = 3'd0; enable = 1'b1; reset = 1'b1; clk = 1'b0; #5;
        clk = 1'b1; #5; 
        reset = 1'b0; clk = 1'b0; #5;
        for (int i = 0; i < 6; i++) begin
            state = 3'(i);
            waiting(1000);
        end
    end

endmodule