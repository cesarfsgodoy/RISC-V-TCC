/**
 *  Wishbone Master Interface
 * 
 * Responsabilidade: Conectar o estagio MEM da pipeline com o barramento Wishbone
 * 
 * Sinais:
 * - Lado CPU (Interno): addr_in, data_in, mem_write, mem_read (do estágio EX/MEM)
 * - Lado Wishbone (Externo): adr_o, dat_o, we_o, stb_o, cyc_o (para o Interconnect)
 * - Retorno do Barramento: dat_i, ack_i (do Interconnect)
 * - Controle de Pipeline: stall_o, data_out_wb
 */

module wb_master_interface #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input [ADDR_WIDTH-1:0] addr_in,
    input [DATA_WIDTH-1:0] data_in,
    input mem_write,
    input mem_read,
    
    output [ADDR_WIDTH-1:0] adr_o,
    output [DATA_WIDTH-1:0] dat_o,
    output we_o,
    output stb_o,
    output cyc_o,
    
    input [DATA_WIDTH-1:0] dat_i,
    input ack_i,
    
    output stall_o,
    output [DATA_WIDTH-1:0] data_out_wb
);
    assign stb_o = mem_write || mem_read;
    assign cyc_o = mem_write || mem_read;
    
    assign we_o = mem_write;
    
    assign stall_o = (stb_o && !ack_i);
    
    assign adr_o = addr_in;
    assign dat_o = data_in;
    assign data_out_wb = dat_i;

endmodule
