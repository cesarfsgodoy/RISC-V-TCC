`timescale 1ns / 100ps

module tb_uart_teste_rx();
    reg CLK;// CLK_MEM;
    reg rst;
	 reg UART_RXD;
	 wire UART_TXD;

    soc_top dut (
        .CLK(CLK),
        .rst(rst),
		  .UART_RXD(UART_RXD),
		  .UART_TXD(UART_TXD)
    );

	initial begin
		 $readmemh("C:/tcc/riscv_tcc/instruction_memory/teste_uart_rx.txt", dut.cpu.instMem.rom);
	end
	
	initial begin
        dut.ram.dat_mem.mem[1] = 32'h8000_0000;
    end

	
    initial begin
        // Força a linha de recepção a começar em nível alto (repouso)
        UART_RXD = 1'b1; 
        
        // Espera 100 microssegundos (tempo suficiente para a CPU inicializar e transmitir o 0x55 dela)
        #100000; 
        
        $display("Simulando: Injetando caractere 0x5A via Hardware no RX...");
        
        // --- FRAME SERIAL UART (LSB first) ---
        UART_RXD = 1'b0; #320; // Start Bit (0)
        UART_RXD = 1'b0; #320; // Bit 0 (0)
        UART_RXD = 1'b1; #320; // Bit 1 (1)
        UART_RXD = 1'b0; #320; // Bit 2 (0)
        UART_RXD = 1'b1; #320; // Bit 3 (1)
        UART_RXD = 1'b1; #320; // Bit 4 (1)
        UART_RXD = 1'b0; #320; // Bit 5 (0)
        UART_RXD = 1'b1; #320; // Bit 6 (1)
        UART_RXD = 1'b0; #320; // Bit 7 (0)
        UART_RXD = 1'b1; #320; // Stop Bit (1)
        
        $display("Simulando: Envio de dado para a UART concluído.");
    end

    initial   CLK = 1'b0;
    always #10 CLK = ~CLK;

    initial rst = 1'b1;
    initial #20 rst = 1'b0;
	 

    initial begin
        $display("Iniciando teste da microarquitetura RISC-V Pipeline...");
        #120000
        $display("Encerrando teste da microarquitetura RISC...");
        $stop;
    end
	 
	 wire [31:0] reg_10, reg_11, reg_12, reg_13, reg_14, reg_15;
					 
	 assign reg_10 = dut.cpu.regFile.registers[10];
	 assign reg_11 = dut.cpu.regFile.registers[11];
	 assign reg_12 = dut.cpu.regFile.registers[12];
	 assign reg_13 = dut.cpu.regFile.registers[13];
	 assign reg_14 = dut.cpu.regFile.registers[14];
	 assign reg_15 = dut.cpu.regFile.registers[15];
	 
	 wire [31:0] PC;
	 assign PC = dut.cpu.PC;
	 
	 wire [31:0] Instr;
	 assign Instr = dut.cpu.Instr;

endmodule
