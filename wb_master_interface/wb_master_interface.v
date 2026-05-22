/**
 * Módulo: Wishbone Master Interface
 * 
 * Responsabilidade: Conectar o estágio MEM da pipeline com o barramento Wishbone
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
    // ===== Lado CPU (Interno) - Do estágio EX/MEM =====
    input [ADDR_WIDTH-1:0] addr_in,       // Endereço de acesso
    input [DATA_WIDTH-1:0] data_in,       // Dados a escrever
    input mem_write,                       // Sinal de escrita
    input mem_read,                        // Sinal de leitura
    
    // ===== Lado Wishbone (Externo) - Para o Interconnect =====
    output [ADDR_WIDTH-1:0] adr_o,        // Endereço Wishbone
    output [DATA_WIDTH-1:0] dat_o,        // Dados de saída Wishbone
    output we_o,                           // Write Enable
    output stb_o,                          // Strobe (válido)
    output cyc_o,                          // Cycle (requisição ativa)
    
    // ===== Retorno do Barramento (Do Interconnect) =====
    input [DATA_WIDTH-1:0] dat_i,         // Dados de retorno
    input ack_i,                           // Acknowledge
    
    // ===== Controle de Pipeline =====
    output stall_o,                        // Stall para pipeline
    output [DATA_WIDTH-1:0] data_out_wb   // Dados para MEM/WB
);

    // ===== Lógica Puramente Combinacional =====
    
    // 1. Ativação do barramento: stb_o e cyc_o ficam altos se há requisição
    assign stb_o = mem_write || mem_read;
    assign cyc_o = mem_write || mem_read;
    
    // 2. Aperto de mão: we_o é cópia direta de mem_write
    assign we_o = mem_write;
    
    // 3. Trava (Stall): fica alto enquanto (stb_o ativo E ack_i for zero)
    assign stall_o = (stb_o && !ack_i);
    
    // 4. Roteamento direto de endereço e dados
    assign adr_o = addr_in;
    assign dat_o = data_in;
    assign data_out_wb = dat_i;

endmodule
