`timescale 1ns / 100ps

module uart_rx (
    input  wire       clk,           // Clock de 50MHz da placa
    input  wire       rst,           // Reset ativo em alto
    input  wire       rx_pin,        // Pino físico de entrada (Vem do PC)
    input  wire       rx_tick,       // Ticks do baud_rate_gen (16x)
    output reg        rx_done_tick,  // Pulso de 1 ciclo indicando fim da recepção
    output wire [7:0] dout           // Byte paralelo reconstruído
);

    // Definição dos Estados
    localparam [1:0] IDLE  = 2'b00,
                     START = 2'b01,
                     DATA  = 2'b10,
                     STOP  = 2'b11;

    reg [1:0] state_reg, state_next;
    reg [3:0] s_reg, s_next; // Contador de ticks (0 a 15)
    reg [2:0] n_reg, n_next; // Contador de bits recebidos (0 a 7)
    reg [7:0] d_reg, d_next; // Registrador de deslocamento de recepção
    
    // Sincronizador para evitar metaestabilidade no pino de entrada
    reg rx_sync_0, rx_sync_1;
    always @(posedge clk) begin
        rx_sync_0 <= rx_pin;
        rx_sync_1 <= rx_sync_0; // Usamos rx_sync_1 na lógica interna
    end

    // 1. Elementos de Memória
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state_reg    <= IDLE;
            s_reg        <= 4'b0;
            n_reg        <= 3'b0;
            d_reg        <= 8'b0;
        end else begin
            state_reg    <= state_next;
            s_reg        <= s_next;
            n_reg        <= n_next;
            d_reg        <= d_next;
        end
    end

    // 2. Lógica Combinacional do Próximo Estado
    always @* begin
        state_next   = state_reg;
        s_next       = s_reg;
        n_next       = n_reg;
        d_next       = d_reg;
        rx_done_tick = 1'b0; // Só vira 1 por um ciclo no fim do estado STOP

        case (state_reg)
            IDLE: begin
                if (rx_sync_1 == 1'b0) begin // Detectou Start Bit (borda de descida)
                    state_next = START;
                    s_next     = 4'b0;
                end
            end

            START: begin
                if (rx_tick) begin
                    if (s_reg == 7) begin // Chegou exatamente no meio do bit
                        state_next = DATA;
                        s_next     = 4'b0;
                        n_next     = 3'b0;
                    end else begin
                        s_next = s_reg + 4'b1;
                    end
                end
            end

            DATA: begin
                if (rx_tick) begin
                    if (s_reg == 15) begin // Avançou 1 período completo de bit (meio do bit atual)
                        s_next = 4'b0;
                        d_next = {rx_sync_1, d_reg[7:1]}; // Desloca para a direita e insere o bit no topo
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
                if (rx_tick) begin
                    if (s_reg == 15) begin // Meio do Stop bit atingido
                        rx_done_tick = 1'b1; // Notifica o sistema
                        state_next   = IDLE;
                    end else begin
                        s_next = s_reg + 4'b1;
                    end
                end
            end
        endcase
    end

    // 3. Atribuição do Dado de Saída
    assign dout = d_reg;

endmodule