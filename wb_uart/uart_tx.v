`timescale 1ns / 100ps

module uart_tx (
    input  wire       clk,        // Clock de 50MHz da placa
    input  wire       rst,        // Reset ativo em alto
    input  wire       tx_tick,    // Ticks vindos do baud_rate_gen
    input  wire       tx_start,   // Comando de início (1 ciclo de clock)
    input  wire [7:0] din,        // Byte a ser transmitido
    output reg        tx_busy,    // Flag de ocupado (vai para o registrador de Status)
    output reg        tx_pin      // Pino físico que vai no Pin Planner
);

    // Definição dos Estados usando codificação localparam
    localparam [1:0] IDLE  = 2'b00,
                     START = 2'b01,
                     DATA  = 2'b10,
                     STOP  = 2'b11;

    reg [1:0] state_reg, state_next;
    reg [3:0] s_reg, s_next; // Contador de ticks (0 a 15)
    reg [2:0] n_reg, n_next; // Contador de bits transmitidos (0 a 7)
    reg [7:0] b_reg, b_next; // Registrador de deslocamento de dados (Shift Register)
    reg       tx_reg, tx_next;

    // 1. Elementos de Memória (Registradores)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state_reg <= IDLE;
            s_reg     <= 4'b0;
            n_reg     <= 3'b0;
            b_reg     <= 8'b0;
            tx_reg    <= 1'b1; // Linha serial em repouso começa em 1
        end else begin
            state_reg <= state_next;
            s_reg     <= s_next;
            n_reg     <= n_next;
            b_reg     <= b_next;
            tx_reg    <= tx_next;
        end
    end

    // 2. Lógica Combinacional do Próximo Estado
    always @* begin
        state_next = state_reg;
        s_next     = s_reg;
        n_next     = n_reg;
        b_next     = b_reg;
        tx_next    = tx_reg;
        tx_busy    = 1'b1; // Default: ocupado em quase todos os estados

        case (state_reg)
            IDLE: begin
                tx_busy = 1'b0; // Livre para receber dados
                tx_next = 1'b1; // Mantém linha em 1
                if (tx_start) begin
                    state_next = START;
                    s_next     = 4'b0;
                    b_next     = din; // Captura o dado paralelo
                end
            end

            START: begin
                tx_next = 1'b0; // Puxa a linha para 0 (Start bit)
                if (tx_tick) begin
                    if (s_reg == 15) begin
                        state_next = DATA;
                        s_next     = 4'b0;
                        n_next     = 3'b0;
                    end else begin
                        s_next = s_reg + 4'b1;
                    end
                end
            end

            DATA: begin
                tx_next = b_reg[0]; // Envia o bit menos significativo atual
                if (tx_tick) begin
                    if (s_reg == 15) begin
                        s_next = 4'b0;
                        b_next = b_reg >> 1; // Desloca o dado para a direita
                        if (n_reg == 7) begin
                            state_next = STOP;
                        end else begin
                            n_next = n_reg + 3'b1;
                        end
                    end else begin
                        s_next = s_reg + 4'b1;
                    end
                end
            end

            STOP: begin
                tx_next = 1'b1; // Força a linha para 1 (Stop bit)
                if (tx_tick) begin
                    if (s_reg == 15) begin
                        state_next = IDLE;
                    end else begin
                        s_next = s_reg + 4'b1;
                    end
                end
            end
            
            default: begin
                state_next = IDLE;
            end
        endcase
    end

    // 3. Atribuição da Saída Física
    always @(posedge clk) begin
        tx_pin <= tx_reg; // Buffer de saída para evitar glitches no pino da FPGA
    end

endmodule