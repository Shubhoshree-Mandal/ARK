`timescale 1ns / 1ps

module tb_adder_8bit;
    reg  [7:0] a;
    reg  [7:0] b;
    reg        cin;
    wire [7:0] sum;
    wire       cout;

    adder_8bit dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer i;

    initial begin

        $dumpfile("adder_wave.vcd");
        $dumpvars(0, tb_adder_8bit);

        // Displaying header in terminal
        $display("Time |   a   +   b   + cin | cout  sum (dec)");
        $display("---------------------------------------------");

        // 1. Directed Case: 0 + 0
        a = 8'd0;   b = 8'd0;   cin = 1'b0; #10;
        $display("%4t | %3d   + %3d   +  %b  |  %b   %3d", $time, a, b, cin, cout, sum);

        // 2. Directed Case: 255 + 1 (overflows 8 bits -> sum = 0, cout = 1)
        a = 8'd255; b = 8'd1;   cin = 1'b0; #10;
        $display("%4t | %3d   + %3d   +  %b  |  %b   %3d", $time, a, b, cin, cout, sum);

        // 3. Directed Case: Full Carry Propagation (1111_1111 + 0000_0000 + cin=1)
        // Carry ripples from bit 0 all the way through bit 7 to cout
        a = 8'b1111_1111; b = 8'b0000_0000; cin = 1'b1; #10;
        $display("%4t | %3d   + %3d   +  %b  |  %b   %3d", $time, a, b, cin, cout, sum);

        // 4. Directed Case: Max values (255 + 255 + 1 = 511 -> sum = 255, cout = 1)
        a = 8'd255; b = 8'd255; cin = 1'b1; #10;
        $display("%4t | %3d   + %3d   +  %b  |  %b   %3d", $time, a, b, cin, cout, sum);

        // 5. Random Cases (5 iterations)
        for (i = 0; i < 5; i = i + 1) begin
            a   = $random;
            b   = $random;
            cin = $random % 2;
            #10;
            $display("%4t | %3d   + %3d   +  %b  |  %b   %3d", $time, a, b, cin, cout, sum);
        end

        $finish;
    end
endmodule