`timescale 1ns / 1ps

module traffic_fsm(
    input wire clk,
    input wire rstn,
    input wire [3:0] ambulance, // SW0-SW3
    output reg [3:0] green,
    output reg [3:0] yellow,
    output reg [3:0] red,
    output reg [3:0] blue
);

    // State encoding
    parameter NS_GREEN  = 3'd0;
    parameter NS_YELLOW = 3'd1;
    parameter EW_GREEN  = 3'd2;
    parameter EW_YELLOW = 3'd3;
    parameter AMBULANCE = 3'd4;

    reg [2:0] state, next_state;
    reg [7:0] counter;

    // 1. Next State Logic
    always @(*) begin
        next_state = state;

        case(state)
            NS_GREEN:   if (counter >= 10) next_state = NS_YELLOW; 
            NS_YELLOW:  if (counter >= 5)  next_state = EW_GREEN;
            EW_GREEN:   if (counter >= 10) next_state = EW_YELLOW;
            EW_YELLOW:  if (counter >= 5)  next_state = NS_GREEN;
            AMBULANCE:  if (ambulance == 4'b0000) next_state = NS_GREEN;
        endcase

        // Immediate Override
        if (ambulance != 4'b0000)
            next_state = AMBULANCE;
    end // End of Next State Logic

    // 2. State Flip-Flops & Counter
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            state <= NS_GREEN;
            counter <= 0;
        end else begin
            state <= next_state;

            if (state != next_state)
                counter <= 0;
            else
                counter <= counter + 1;
        end
    end // End of State FF

    // 3. Output Logic
    always @(*) begin
        // Defaults to prevent unintended latches
        red    = 4'b0000;
        yellow = 4'b0000;
        green  = 4'b0000;
        blue   = 4'b0000;

        case(state)
            NS_GREEN: begin
                green[0] = 1; green[2] = 1; 
                red[1]   = 1; red[3]   = 1; 
            end

            NS_YELLOW: begin
                yellow[0] = 1; yellow[2] = 1;
                red[1]    = 1; red[3]    = 1;
            end

            EW_GREEN: begin
                green[1] = 1; green[3] = 1; 
                red[0]   = 1; red[2]   = 1; 
            end

            EW_YELLOW: begin
                yellow[1] = 1; yellow[3] = 1;
                red[0]    = 1; red[2]    = 1;
            end

            AMBULANCE: begin
                // Safety: All Red First
                red   = 4'b1111;
                green = 4'b0000;
                blue  = 4'b0000;

                // Priority Logic
                if (ambulance[0]) begin
                    // North Priority (Green+Blue), South Open (Green)
                    red[0] = 0; green[0] = 1; blue[0] = 1;
                    red[2] = 0; green[2] = 1;
                end
                else if (ambulance[1]) begin
                    // East Priority (Green+Blue), West Open (Green)
                    red[1] = 0; green[1] = 1; blue[1] = 1;
                    red[3] = 0; green[3] = 1;
                end
                else if (ambulance[2]) begin
                    // South Priority (Green+Blue), North Open (Green)
                    red[2] = 0; green[2] = 1; blue[2] = 1;
                    red[0] = 0; green[0] = 1;
                end
                else if (ambulance[3]) begin
                    // West Priority (Green+Blue), East Open (Green)
                    red[3] = 0; green[3] = 1; blue[3] = 1;
                    red[1] = 0; green[1] = 1;
                end
            end // End of AMBULANCE Case
        endcase // End of Case Statement
    end // End of Output Logic

endmodule