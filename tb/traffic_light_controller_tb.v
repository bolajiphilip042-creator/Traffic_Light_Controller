module testbench;

    reg clk, reset;
    wire A_red, A_yellow, A_green, B_red, B_yellow, B_green;

    traffic_light_controller dut(clk, reset,
        A_red, A_yellow, A_green, B_red, B_yellow, B_green);

    // Make a clock: flips every 5 ns, so one tick = 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // Print the lights every time they change
    initial $monitor("time=%0t  A(R,Y,G)=%b%b%b  B(R,Y,G)=%b%b%b",
        $time, A_red, A_yellow, A_green, B_red, B_yellow, B_green);

    // Safety check: both roads green at once is an error
    always @(posedge clk)
        if (A_green && B_green) $display("ERROR: both roads are green!");

    // Press reset, release it, run, then stop
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        reset = 1;
        #12 reset = 0;
        #600 $finish;
    end

endmodule
