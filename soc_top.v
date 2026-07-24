module soc_top (
    input  wire CLK, 
	 
    input  wire rst,
    // output wire [9:0] LEDR,
    // input  wire [9:0] SW,
    output wire UART_TXD,
    input  wire UART_RXD
);

    wire [31:0] w_adr, w_dat_m2s, w_dat_s2m;
    wire w_we, w_stb, w_cyc, w_ack;

    wire ram_stb, uart_stb, adc_stb;
    wire [31:0] ram_dat_o, uart_dat_o, adc_dat_o;
    wire ram_ack, uart_ack, adc_ack;
	 
	 wire rst_aux;
	 
	 assign rst_aux = rst;

    riscv_tcc cpu (
        .CLK(CLK), .rst(rst_aux),
        .adr_o(w_adr), .dat_o(w_dat_m2s), .dat_i(w_dat_s2m),
        .we_o(w_we), .stb_o(w_stb), .cyc_o(w_cyc), .ack_i(w_ack)
    );

    wb_interconnect interconnect (
        .m_adr_i(w_adr), .m_dat_i(w_dat_m2s), .m_we_i(w_we),
        .m_stb_i(w_stb), .m_cyc_i(w_cyc), .m_dat_o(w_dat_s2m), .m_ack_o(w_ack),

        .s0_stb_o(ram_stb), .s0_dat_i(ram_dat_o), .s0_ack_i(ram_ack), // RAM
        .s1_stb_o(uart_stb), .s1_dat_i(uart_dat_o), .s1_ack_i(uart_ack), // UART
        .s2_stb_o(adc_stb), .s2_dat_i(adc_dat_o), .s2_ack_i(adc_ack)  // ADC
        // Outros sinais (adr, dat, we) são replicados pelo interconnect internamente
    );

    wb_ram_slave ram (
        .clk(CLK), .rst(rst_aux),
        .adr_i(w_adr), .dat_i(w_dat_m2s), .we_i(w_we),
        .stb_i(ram_stb), .cyc_i(w_cyc), .dat_o(ram_dat_o), .ack_o(ram_ack)
    );

    wb_uart_slave #(
        .CLK_FREQ(50000000), // Garante a configuração correta para 50MHz
        //.BAUD_RATE(115200)     // Taxa padrão de comunicação
        .BAUD_RATE(3125000)     // Taxa padrão de comunicação
    ) uart (
        .clk(CLK), .rst(rst_aux),
        
        // Conexão com o Barramento Wishbone
        .adr_i(w_adr), 
        .dat_i(w_dat_m2s), 
        .we_i(w_we),
        .stb_i(uart_stb),
        .cyc_i(w_cyc), 
        .dat_o(uart_dat_o), 
        .ack_o(uart_ack),
        
        .uart_tx_pin(UART_TXD),
        .uart_rx_pin(UART_RXD)
    );


endmodule