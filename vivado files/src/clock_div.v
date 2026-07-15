`timescale 1ns / 1ps
// clock_div.v
module clock_div(
    input wire clk_in,        // 100 MHz
    input wire rstn,
    output reg clk_out        // slow clock (~1 Hz)
);

    reg [25:0] count;

    always @(posedge clk_in or negedge rstn) begin
        if (!rstn) begin
            count <= 0;
            clk_out <= 0;
        end else begin
            if (count == 50_000_000) begin // 100 MHz / 1Hz
                count <= 0;
                clk_out <= ~clk_out;
            end else begin
                count <= count + 1;
            end
        end
    end

endmodule