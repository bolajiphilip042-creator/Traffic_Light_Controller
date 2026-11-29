module traffic_light_controller(
    input  clk,
    input  reset,
    output reg A_red, A_yellow, A_green,
    output reg B_red, B_yellow, B_green
);

    // The four states
    parameter S0 = 2'b00;   // A green,  B red    (10 s)
    parameter S1 = 2'b01;   // A yellow, B red    (3 s)
    parameter S2 = 2'b10;   // A red,    B green  (10 s)
    parameter S3 = 2'b11;   // A red,    B yellow (3 s)

    reg [1:0] state;     // which state we are in
    reg [3:0] counter;   // the stopwatch (counts clock ticks)

    // PART 1: the stopwatch and the state switching
    always @(posedge clk) begin
        if (reset) begin
            state   <= S0;
            counter <= 0;
        end
        else begin
            case (state)
                S0: if (counter == 9) begin state <= S1; counter <= 0; end
                    else counter <= counter + 1;

                S1: if (counter == 2) begin state <= S2; counter <= 0; end
                    else counter <= counter + 1;

                S2: if (counter == 9) begin state <= S3; counter <= 0; end
                    else counter <= counter + 1;

                S3: if (counter == 2) begin state <= S0; counter <= 0; end
                    else counter <= counter + 1;
            endcase
        end
    end

    // PART 2: which lights are on in each state
    always @(*) begin
        A_red = 0; A_yellow = 0; A_green = 0;
        B_red = 0; B_yellow = 0; B_green = 0;

        case (state)
            S0: begin A_green  = 1; B_red    = 1; end
            S1: begin A_yellow = 1; B_red    = 1; end
            S2: begin A_red    = 1; B_green  = 1; end
            S3: begin A_red    = 1; B_yellow = 1; end
        endcase
    end

endmodule
