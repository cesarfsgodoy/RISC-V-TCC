`timescale 1ns / 100ps

module baud_rate_gen #(
    parameter CLK_FREQ  = 50000000, // 50 MHz (Padrão da DE10-Lite)
    parameter BAUD_RATE = 9600      // Velocidade desejada
)(
    input  wire clk,
    input  wire rst,
    output wire tx_tick
);

    localparam MAX_COUNT = CLK_FREQ / (BAUD_RATE * 16);
    localparam WIDTH     = $clog2(MAX_COUNT);

    reg [WIDTH-1:0] counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;
        end else begin
            if (counter == (MAX_COUNT - 1)) begin
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end
    end

    assign tx_tick = (counter == (MAX_COUNT - 1));

endmodule