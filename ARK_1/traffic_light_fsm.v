module traffic_light_fsm (
    input  wire clk,    
    input  wire reset,  
    output reg  [2:0] main,   // Main road lights: {Red, Yellow, Green}
    output reg  [2:0] side    // Side road lights: {Red, Yellow, Green}
);

    // Encodings (2 bits needed for 4 states)
    localparam [1:0] S0_MAIN_GREEN  = 2'b00,
                     S1_MAIN_YELLOW = 2'b01,
                     S2_SIDE_GREEN  = 2'b10,
                     S3_SIDE_YELLOW = 2'b11;

    // Light encodings: {Red, Yellow, Green}
    localparam [2:0] RED    = 3'b100,
                     YELLOW = 3'b010,
                     GREEN  = 3'b001;

    // Scaled-down durations (in clock cycles) for readable simulation
    localparam [3:0] GREEN_CYCLES  = 4'd6,
                     YELLOW_CYCLES = 4'd2;

    // Internal registers for current state, next state, and cycle counter
    reg [1:0] state, next_state;
    reg [3:0] timer;

    // Updates only on the rising edge of clk
    always @(posedge clk) begin
        if (reset) begin
            state <= S0_MAIN_GREEN;
            timer <= 4'd0;
        end else begin
            state <= next_state;
            // Reset timer whenever transitioning to a new state; otherwise count up
            if (next_state != state)
                timer <= 4'd0;
            else
                timer <= timer + 4'd1;
        end
    end

    // Deciding whether to stay in current state or move to next state
    always @(*) begin
        next_state = state; // Default: stay in current state

        case (state)
            S0_MAIN_GREEN: begin
                if (timer == GREEN_CYCLES - 1)
                    next_state = S1_MAIN_YELLOW;
            end

            S1_MAIN_YELLOW: begin
                if (timer == YELLOW_CYCLES - 1)
                    next_state = S2_SIDE_GREEN;
            end

            S2_SIDE_GREEN: begin
                if (timer == GREEN_CYCLES - 1)
                    next_state = S3_SIDE_YELLOW;
            end

            S3_SIDE_YELLOW: begin
                if (timer == YELLOW_CYCLES - 1)
                    next_state = S0_MAIN_GREEN;
            end

            default: next_state = S0_MAIN_GREEN;
        endcase
    end
    
    // Outputs depend only on current 'state'
    always @(*) begin
        case (state)
            S0_MAIN_GREEN: begin
                main = GREEN;
                side = RED;
            end

            S1_MAIN_YELLOW: begin
                main = YELLOW;
                side = RED;
            end

            S2_SIDE_GREEN: begin
                main = RED;
                side = GREEN;
            end

            S3_SIDE_YELLOW: begin
                main = RED;
                side = YELLOW;
            end

            default: begin
                main = RED;
                side = RED;
            end
        endcase
    end

endmodule