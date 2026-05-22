/**
 * wb_interconnect.v
 *
 * Interconnect simples e puramente combinacional para 1 mestre e 3 escravos
 * (s0 = RAM, s1 = UART, s2 = ADC).
 *
 * Memory map (32-bit addresses):
 * - RAM : 0x0000_0000 .. 0x0FFF_FFFF (addr[31]==0)
 * - UART: 0x8000_0000 (addr[31:4] == 28'h8000_000)
 * - ADC : 0x8000_0010 (addr[31:4] == 28'h8000_001)
 */

module wb_interconnect #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    // Mestre (CPU)
    input  [ADDR_WIDTH-1:0] m_adr_i,
    input  [DATA_WIDTH-1:0] m_dat_i,
    input                  m_we_i,
    input                  m_stb_i,
    input                  m_cyc_i,
    
    // Escravo 0 (RAM) - sinais para o escravo
    output reg [ADDR_WIDTH-1:0] s0_adr_o,
    output reg [DATA_WIDTH-1:0] s0_dat_o,
    output reg                s0_we_o,
    output reg                s0_stb_o,
    output reg                s0_cyc_o,
    // Resposta do escravo 0
    input  [DATA_WIDTH-1:0] s0_dat_i,
    input                  s0_ack_i,

    // Escravo 1 (UART)
    output reg [ADDR_WIDTH-1:0] s1_adr_o,
    output reg [DATA_WIDTH-1:0] s1_dat_o,
    output reg                s1_we_o,
    output reg                s1_stb_o,
    output reg                s1_cyc_o,
    input  [DATA_WIDTH-1:0] s1_dat_i,
    input                  s1_ack_i,

    // Escravo 2 (ADC)
    output reg [ADDR_WIDTH-1:0] s2_adr_o,
    output reg [DATA_WIDTH-1:0] s2_dat_o,
    output reg                s2_we_o,
    output reg                s2_stb_o,
    output reg                s2_cyc_o,
    input  [DATA_WIDTH-1:0] s2_dat_i,
    input                  s2_ack_i,

    // Resposta final ao mestre
    output reg [DATA_WIDTH-1:0] m_dat_o,
    output reg                m_ack_o
);

    // Seletores (regs usados em bloco comportamental)
    reg sel_ram;   // s0
    reg sel_uart;  // s1
    reg sel_adc;   // s2

    // Usamos addr[31] para separar memória (0) de I/O (1).
    // Para UART/ADC com endereços 0x8000_0000 e 0x8000_0010 com granularidade de 16 bytes,
    // comparamos os bits [31:4] conforme sugerido.
    // Bloco comportamental combinacional
    always @* begin
        // seletores
        sel_ram  = (m_adr_i[31] == 1'b0);
        sel_uart = (m_adr_i[31:4] == 28'h8000_000);
        sel_adc  = (m_adr_i[31:4] == 28'h8000_001);

        // Defaults / réplica dos sinais do mestre
        s0_adr_o = m_adr_i;
        s1_adr_o = m_adr_i;
        s2_adr_o = m_adr_i;

        s0_dat_o = m_dat_i;
        s1_dat_o = m_dat_i;
        s2_dat_o = m_dat_i;

        s0_we_o  = m_we_i;
        s1_we_o  = m_we_i;
        s2_we_o  = m_we_i;

        s0_cyc_o = m_cyc_i;
        s1_cyc_o = m_cyc_i;
        s2_cyc_o = m_cyc_i;

        // stb seletivo
        s0_stb_o = m_stb_i & sel_ram;
        s1_stb_o = m_stb_i & sel_uart;
        s2_stb_o = m_stb_i & sel_adc;

        // multiplexação de dados e ack
        if (sel_ram) begin
            m_dat_o = s0_dat_i;
            m_ack_o = s0_ack_i;
        end else if (sel_uart) begin
            m_dat_o = s1_dat_i;
            m_ack_o = s1_ack_i;
        end else if (sel_adc) begin
            m_dat_o = s2_dat_i;
            m_ack_o = s2_ack_i;
        end else begin
            m_dat_o = {DATA_WIDTH{1'b0}};
            m_ack_o = 1'b0;
        end
    end

endmodule
