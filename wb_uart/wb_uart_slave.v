`timescale 1ns / 100ps

module wb_uart_slave #(
    parameter CLK_FREQ  = 50000000, // 50 MHz da DE10-Lite
    parameter BAUD_RATE = 9600
)(
    input  wire        clk,
    input  wire        rst,
    
    // ===== Interface Wishbone Slave =====
    input  wire [31:0] adr_i,
    input  wire [31:0] dat_i,
    input  wire        we_i,
    input  wire        stb_i,
    input  wire        cyc_i,
    output reg  [31:0] dat_o,
    output reg         ack_o,
    
    // ===== Pinos Físicos Externos =====
    output wire        uart_tx_pin, // Mapear para o pino TX no GPIO/Arduino
    input  wire        uart_rx_pin  // Mapear para o pino RX no GPIO/Arduino
);

    // Sinais internos de interconexão
    wire tx_tick;
    wire tx_busy;
    wire rx_done_tick;
    wire [7:0] rx_data_out;
    
    // Registradores internos da UART
    reg [7:0] reg_tx_data;
    reg       tx_start;
    reg [7:0] reg_rx_data;
    reg       reg_rx_ready;

    // 1. Instanciação do Gerador de Baud Rate (Oversampling 16x)
    baud_rate_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_unit (
        .clk(clk),
        .rst(rst),
        .tx_tick(tx_tick)
    );

    // 2. Instanciação do Transmissor (TX)
    uart_tx tx_unit (
        .clk(clk),
        .rst(rst),
        .tx_tick(tx_tick),
        .tx_start(tx_start),
        .din(reg_tx_data),
        .tx_busy(tx_busy),
        .tx_pin(uart_tx_pin)
    );

    // 3. Instanciação do Receptor (RX)
    uart_rx rx_unit (
        .clk(clk),
        .rst(rst),
        .rx_pin(uart_rx_pin),
        .rx_tick(tx_tick), // RX usa o mesmo tick de 16x para amostragem
        .rx_done_tick(rx_done_tick),
        .dout(rx_data_out)
    );

    // 4. Lógica de Controle do Receptor e Limpeza Automática
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            reg_rx_data  <= 8'b0;
            reg_rx_ready <= 1'b0;
        end else begin
            if (rx_done_tick) begin
                reg_rx_data  <= rx_data_out; // Salva o byte vindo da FSM do RX
                reg_rx_ready <= 1'b1;        // Sinaliza ao CPU que há dado novo
            end else if (stb_i && cyc_i && !we_i && (adr_i[3:0] == 4'h4)) begin
                // Se o mestre ler o registrador RX_DATA (offset 4), limpa a flag por hardware
                reg_rx_ready <= 1'b0;
            end
        end
    end

    // 5. Interface de Escrita Wishbone (CPU -> UART)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            reg_tx_data <= 8'b0;
            tx_start    <= 1'b0;
        end else begin
            tx_start <= 1'b0; // O pulso de início deve durar apenas 1 ciclo de clock
            
            // Só aceita escrita se o ciclo for válido e não tiver dado ACK ainda
            if (stb_i && cyc_i && we_i && !ack_o) begin
                case (adr_i[3:0])
                    4'h0: begin // Escrita no TX_DATA
                        reg_tx_data <= dat_i[7:0];
                        tx_start    <= 1'b1; // Dispara a transmissão física
                    end
                endcase
            end
        end
    end

    // 6. Interface de Leitura Wishbone (UART -> CPU)
    always @* begin
        case (adr_i[3:0])
            4'h0:    dat_o = {24'b0, reg_tx_data};
            4'h4:    dat_o = {24'b0, reg_rx_data};
            4'h8:    dat_o = {30'b0, reg_rx_ready, tx_busy}; // Mapeamento de Status
            default: dat_o = 32'b0;
        endcase
    end

    // 7. Geração do sinal de Acknowledge (ACK)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ack_o <= 1'b0;
        end else begin
            // Responde com ACK no ciclo seguinte à requisição do barramento
            ack_o <= stb_i && cyc_i && !ack_o;
        end
    end

endmodule