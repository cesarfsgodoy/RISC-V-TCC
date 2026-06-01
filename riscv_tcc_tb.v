`timescale 1ns / 100ps

module riscv_tcc_tb();
    reg CLK;// CLK_MEM;
    reg rst;

    // riscv_tcc dut(
    //     .CLK(CLK),
    //     .rst(rst)
    // );

    soc_top dut (
        .CLK(CLK),
		  //.CLK_MEM(CLK_MEM),
        .rst(rst)
    );

	initial begin
		 $readmemh("C:/tcc/riscv_tcc/instruction_memory/data_3.txt", dut.cpu.instMem.rom);
	end
	
    initial begin
        dut.ram.dat_mem.mem[0] <= 32'h00000000;
        dut.ram.dat_mem.mem[1] <= 32'h00000001;
        dut.ram.dat_mem.mem[2] <= 32'h00000002;
        dut.ram.dat_mem.mem[3] <= 32'h00000003;
        dut.ram.dat_mem.mem[4] <= 32'h00000004;
        dut.ram.dat_mem.mem[5] <= 32'h00000005;
        dut.ram.dat_mem.mem[6] <= 32'h00000006;
        dut.ram.dat_mem.mem[7] <= 32'h00000007;
        dut.ram.dat_mem.mem[8] <= 32'h00000008;
        dut.ram.dat_mem.mem[9] <= 32'h00000009;
    end

    initial   CLK = 1'b0;
    always #5 CLK = ~CLK;
	 
	 
	 //initial    CLK_MEM = 1'b0;
    //always #20 CLK_MEM = ~CLK_MEM;
	 
	 

    initial rst = 1'b1;
    initial #10 rst = 1'b0;
	 

    initial begin
        $display("Iniciando teste da microarquitetura RISC-V Pipeline...");
        #8000
        $display("Encerrando teste da microarquitetura RISC...");
        $stop;
    end
	 
	 wire [31:0] reg_1, reg_2, reg_3, reg_4, reg_5,
					 reg_6, reg_7, reg_8;
					 
	 assign reg_1 = dut.cpu.regFile.registers[1];
	 assign reg_2 = dut.cpu.regFile.registers[2];
	 assign reg_3 = dut.cpu.regFile.registers[3];
	 assign reg_4 = dut.cpu.regFile.registers[4];
	 assign reg_5 = dut.cpu.regFile.registers[5];
	 assign reg_6 = dut.cpu.regFile.registers[6];
	 assign reg_7 = dut.cpu.regFile.registers[7];
	 assign reg_8 = dut.cpu.regFile.registers[8];
	 
	 wire [31:0] PC;
	 
	 assign PC = dut.cpu.PC;

endmodule
