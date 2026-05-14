`timescale 1ns / 100ps

module top_tb_ativ_2();
    reg CLK;
    reg rst;

    top_ativ_2_3 dut(
        .CLK(CLK),
        .rst(rst)
    );

    initial begin
        $readmemh("/home/aluno/cidigital/aula_14_23_pipe_risc_5/pipe_5_RISC/instruction_memory/data_2.txt", dut.instMem.rom);
    end

    initial begin
        dut.dataMem.mem[0] <= 32'h00000000;
        dut.dataMem.mem[1] <= 32'h00000001;
        dut.dataMem.mem[2] <= 32'h00000002;
        dut.dataMem.mem[3] <= 32'h00000003;
        dut.dataMem.mem[4] <= 32'h00000004;
        dut.dataMem.mem[5] <= 32'h00000005;
        dut.dataMem.mem[6] <= 32'h00000006;
        dut.dataMem.mem[7] <= 32'h00000007;
        dut.dataMem.mem[8] <= 32'h00000008;
        dut.dataMem.mem[9] <= 32'h00000009;
    end

    initial   CLK = 1'b0;
    always #5 CLK = ~CLK;

    initial rst = 1'b1;
    initial #10 rst = 1'b0;

    initial begin
        $display("Iniciando teste da microarquitetura RISC-V Pipeline...");
        #1000
        $display("Encerrando teste da microarquitetura RISC...");
        $stop;
    end

endmodule
