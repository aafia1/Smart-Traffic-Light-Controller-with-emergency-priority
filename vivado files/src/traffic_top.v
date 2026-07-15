`timescale 1ns / 1ps
// traffic_top.v
module traffic_top (
    input  wire CLK100MHZ,
    input  wire btn_resetn,
    input  wire [3:0] sw_amb,      // SW0-SW3
    output wire [15:0] led         // LD0-LD15
);

    wire slow_clk;
    wire [3:0] red, yellow, green, blue;

    // Clock divider
    clock_div u_clk(.clk_in(CLK100MHZ), .rstn(btn_resetn), .clk_out(slow_clk));

    // FSM
    traffic_fsm u_fsm(
        .clk(slow_clk),
        .rstn(btn_resetn),
        .ambulance(sw_amb),
        .green(green),
        .yellow(yellow),
        .red(red),
        .blue(blue)
    );

    // LED mapping
    assign led[0]  = red[0];
    assign led[1]  = yellow[0];
    assign led[2]  = green[0];
    assign led[3]  = blue[0];

    assign led[4]  = red[1];
    assign led[5]  = yellow[1];
    assign led[6]  = green[1];
    assign led[7]  = blue[1];

    assign led[8]  = red[2];
    assign led[9]  = yellow[2];
    assign led[10] = green[2];
    assign led[11] = blue[2];

    assign led[12] = red[3];
    assign led[13] = yellow[3];
    assign led[14] = green[3];
    assign led[15] = blue[3];

endmodule