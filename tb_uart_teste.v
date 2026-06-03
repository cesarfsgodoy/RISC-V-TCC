`timescale 1ns / 100ps

module tb_uart_teste();
    reg CLK;
    reg rst;
	 
	 wire UART_TXD;
	 wire [1:0] STATE_REG;
	 wire [3:0] S_REG;
	 wire [31:0] reg_10, reg_11, reg_12, reg_13;

    soc_top dut (
        .CLK(CLK),
        .rst(rst),
		  .UART_TXD(UART_TXD)
    );

	initial begin
		 $readmemh("C:/tcc/riscv_tcc/instruction_memory/teste_uart.txt", dut.cpu.instMem.rom);
	end
	
    initial begin
        dut.ram.dat_mem.mem[1] = 32'h8000_0000;
    end

    initial   CLK = 1'b0;
    always #10 CLK = ~CLK;
	 

    initial rst = 1'b1;
    initial #20 rst = 1'b0;
	 

    initial begin
        $display("Iniciando teste da microarquitetura RISC-V Pipeline...");
        #4000
        $display("Encerrando teste da microarquitetura RISC...");
        $stop;
    end
	 
	 assign STATE_REG = dut.uart.tx_unit.state_reg;
	 assign S_REG = dut.uart.tx_unit.s_reg;
	 
	 assign reg_10 = dut.cpu.regFile.registers[10];
	 assign reg_11 = dut.cpu.regFile.registers[11];
	 assign reg_12 = dut.cpu.regFile.registers[12];
	 assign reg_13 = dut.cpu.regFile.registers[13];
	 
	 wire [31:0] PC;
	 
	 assign PC = dut.cpu.PC;
	 
	 wire [31:0] Instr;
	 
	 assign Instr = dut.cpu.Instr;

endmodule
