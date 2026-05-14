module pc_tb;
    reg             CLK;
    reg             rst;
    reg             branchFlag;
    reg             zeroFlag;
    reg             jumpFlag;
    reg     [31:0]  jumpAddress;
    reg     [31:0]  branchOffset;
    wire    [31:0]  PC;
    wire            flush_INST_CTRL_ID;

    pc dut(
        .CLK(CLK),
        .rst(rst),
        .branchFlag(branchFlag),
        .zeroFlag(zeroFlag),
        .jumpFlag(jumpFlag),
        .jumpAddress(jumpAddress),
        .branchOffset(branchOffset),
        .PC(PC),
        .flush_INST_CTRL_ID(flush_INST_CTRL_ID)
    );

    initial   CLK = 1'b0;
    always #5 CLK = ~CLK;

    initial begin
        rst = 1'b1;
        branchFlag = 1'b0;
        zeroFlag = 1'b0;
        jumpFlag = 1'b0;
        jumpAddress = 32'h00000000;
        branchOffset = 32'h00000000;
        #20 rst = 1'b0;

        // Teste 1: Incremento normal do PC
        #40;

        // Teste 2: Branch taken
        branchFlag = 1'b1;
        zeroFlag = 1'b1;
        branchOffset = 32'h00000004; // Deslocamento de +4
        #20;

        // Teste 3: Jump
        branchFlag = 1'b0;
        zeroFlag = 1'b0;
        jumpFlag = 1'b1;
        jumpAddress = 32'h00000010; // Endereco de salto
        #20;

        // Teste 4: Reset
        rst = 1'b1;
        #20 rst = 1'b0;

        // Finaliza a simulacao
        #40 $finish;
    end

    initial begin
        $monitor("Time: %0dns | PC: h%8h | flush_INST_CTRL_ID: %b", $time, PC, flush_INST_CTRL_ID);
    end

endmodule