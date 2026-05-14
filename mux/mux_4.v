`timescale 1ns / 100ps


module mux_4 (
    input wire [31:0] in0,
    input wire [31:0] in1,
    input wire [31:0] in2,
    input wire [31:0] in3,
    input wire [1:0] sel,
    output reg [31:0] d
);

    always @(*) begin
        case (sel)
            2'b00: d = in0;
            2'b01: d = in1;
            2'b10: d = in2;
            2'b11: d = in3;
            default: d = 32'h00000000;
        endcase
    end
endmodule