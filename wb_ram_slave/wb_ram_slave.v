module wb_ram_slave(
    input clk, rst,
    // Interface Wishbone (Vem do Interconnect)
    input [31:0] adr_i,
    input [31:0] dat_i,
    input we_i, stb_i, cyc_i,
    output [31:0] dat_o,
    output reg ack_o
);

    data_memory dat_mem (
        .CLK(clk),
        .WE(we_i & stb_i & cyc_i),
        .A(adr_i),
        .WD(dat_i),
        .RD(dat_o)
    );

    // Geração do ACK
    always @(posedge clk) begin
        if (rst) 
            ack_o <= 1'b0;
        else 
            // O ACK sobe quando há uma requisição e desce no ciclo seguinte
            ack_o <= (stb_i && cyc_i && !ack_o);
    end

endmodule