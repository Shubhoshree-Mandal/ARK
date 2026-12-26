`timescale 1ns / 1ps

module tb_traffic_light;

    reg clk;
    reg reset;
    wire [2:0] main;
    wire [2:0] side;

    traffic_light_fsm dut (
        .clk   (clk),
        .reset (reset),
        .main  (main),
        .side  (side)
    );

    // Generating a 10 ns time period clock:
    initial clk = 0;
    always #5 clk = ~clk;

    // Applying stimulus and dumping waveforms
    initial begin
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, tb_traffic_light);

        $display("Time(ns) | rst | state | timer | main(RYG) | side(RYG)");
        $monitor("%8t |  %b  |   %b  |  %2d   |    %b    |    %b",
                 $time, reset, dut.state, dut.timer, main, side);

        // 1. Applying active-high reset at the start
        reset = 1;
        #20;          // Holding reset for 2 clock cycles
        reset = 0;

        // 2. Letting it run for > 2 full cycles
        // One full cycle = 6 + 2 + 6 + 2 = 16 clock cycles = 160 ns
        // Two full cycles = 320 ns; run 360 ns to see start of 3rd cycle
        #360;

        // 3. Test mid-operation reset to verify return to S0_MAIN_GREEN
        reset = 1;
        #20;
        reset = 0;
        #60;

        $finish;
    end

endmodule
