`timescale 1ns / 100ps

module instruction_memory(
    input  wire [31:0] A,  //  endereco
    output wire [31:0] RD  //  dados
);

    //  declara a memoria rom
    reg [31:0] rom [0:255];

    //  le os dados do endereco selecionado
    assign RD = rom[A >> 2];
	 
	 //$readmemh("C:/tcc/riscv_tcc/instruction_memory/teste_uart.txt", dut.cpu.instMem.rom);
	 //initial begin
		 //$readmemh("C:/tcc/riscv_tcc/instruction_memory/data_3.txt", rom);
		//end
	//initial begin
		 //$readmemh("C:/tcc/riscv_tcc/instruction_memory/teste_uart_transmissor.txt", rom);
		 //$readmemh("C:/tcc/riscv_tcc/instruction_memory/teste_uart_receptor.txt", rom);
		 //$readmemh("C:/tcc/riscv_tcc/instruction_memory/teste_uart_unifei.txt", rom);
		//end
		

endmodule
