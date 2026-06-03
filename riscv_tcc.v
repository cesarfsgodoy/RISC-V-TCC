`timescale 1ns / 100ps

module riscv_tcc(
    input wire CLK, rst,
    // Sinais do Barramento Wishbone Master
    output wire [31:0] adr_o, // Endereço
    output wire [31:0] dat_o, // Dados saindo para periféricos (SW)
    input  wire [31:0] dat_i, // Dados entrando dos periféricos (LW)
    output wire        we_o,  // 1 para escrita, 0 para leitura
    output wire        stb_o, // Inicia transação
    output wire        cyc_o, // Ciclo ativo
    input  wire        ack_i  // Resposta do periférico
);


    wire stall_wb;

    wire        PCSrc;
    wire        ResultSrc;
    wire        MemWrite;
    wire [ 2:0] ALUControl;
    wire        ALUSrc;
    wire [ 1:0] ImmSrc;
    wire        RegWrite;

    wire        branchFlag;
    wire        jumpFlag;
    wire [31:0] jumpAddress;
    wire        flush_INST_CTRL_ID;
    
    wire [31:0] Instr;
    wire [31:0] Instr_REG;
    wire [31:0] PC;
    wire [31:0] PC_IFID;
    wire [31:0] PC_IDEX;
    wire [31:0] PCPlus4;
    wire [31:0] PCTarget;

    wire [31:0] ImmExt;
    wire [31:0] ImmExt_REG;
    wire [31:0] WriteData;
    wire [31:0] WriteData_EXMEM;
    wire [31:0] SrcA;
    wire [31:0] RD1_REG;
    wire [31:0] RD2_REG;
    wire [31:0] SrcB;
    wire        Zero;
    wire [31:0] ALUResult;
    wire [31:0] ALUResult_Out;
    wire [31:0] ALUResult_reg_c;
    wire [31:0] ALUResult_reg_d;
    wire [31:0] ReadData;
    wire [31:0] ReadData_REG;
    wire [31:0] Result;

    //wires de controle estagio IDEX
    wire        PCSrc_IDEX;
    wire        ResultSrc_IDEX;
    wire        MemWrite_IDEX;
    wire [ 2:0] ALUControl_IDEX;
    wire        ALUSrc_IDEX;
    wire [ 1:0] ImmSrc_IDEX;
    wire        RegWrite_IDEX;
    wire [ 4:0] Instr_CTRL_IDEX;
    wire        branchFlag_IDEX;

    //wires de controle estagio EXMEM
    wire        PCSrc_EXMEM;
    wire        ResultSrc_EXMEM;
    wire        MemWrite_EXMEM;
    wire [ 2:0] ALUControl_EXMEM;
    wire        ALUSrc_EXMEM;
    wire [ 1:0] ImmSrc_EXMEM;
    wire        RegWrite_EXMEM;
    wire [ 4:0] Instr_CTRL_EXMEM;

    //wires de controle estagio MEMWB
    wire        PCSrc_MEMWB;
    wire        ResultSrc_MEMWB;
    wire        MemWrite_MEMWB;
    wire [ 2:0] ALUControl_MEMWB;
    wire        ALUSrc_MEMWB;
    wire [ 1:0] ImmSrc_MEMWB;
    wire        RegWrite_MEMWB;
    wire [ 4:0] Instr_CTRL_MEMWB;



    localparam  DATA_WIDTH = 32;
    localparam  ADDR_WIDTH = 5;
    localparam  REG_COUNT  = 32;

    pc programCounter(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .branchFlag(branchFlag_IDEX),
        .zeroFlag(Zero),
        .jumpFlag(jumpFlag),
        .PCTarget(PCTarget),
        //.branchOffset(ImmExt),
        .PC(PC),
        .flush_INST_CTRL_ID(flush_INST_CTRL_ID)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_PC_IFID(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(PC),
        .q(PC_IFID)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_PC_IDEX(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(PC_IFID),
        .q(PC_IDEX)
    );

    adder somaTarget(
        .a_in(PC_IDEX),
        .b_in(ImmExt),
        .car_in(1'b0),
        .result(PCTarget),
        .car_out()
    );

    instruction_memory instMem(
        .A(PC),
        .RD(Instr_REG)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_INST(
        .CLK(CLK),
        .rst(rst | flush_INST_CTRL_ID),
        .en(!stall_wb),
        .d(Instr_REG),
        .q(Instr)
    );

    register_file#(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .REG_COUNT(REG_COUNT)
    ) regFile(
        .CLK(CLK),
        .WE3(RegWrite_MEMWB),
        .WD3(Result),
        .A1(Instr[19:15]),
        .A2(Instr[24:20]),
        .A3(Instr_CTRL_MEMWB),
        .RD1(RD1_REG),
        .RD2(RD2_REG)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_regFileA_IDEX(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(RD1_REG),
        .q(SrcA)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_regFileB_IDEX(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(RD2_REG),
        .q(WriteData)
    );

    //registrar writeData do regfile para o estagio EXMEM (para instrucoes de store)
    register#(
        .N(DATA_WIDTH)
    ) reg_writeData_EXMEM(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(WriteData),
        .q(WriteData_EXMEM)
    );

    extend ext1(
        .in(Instr[31:7]),
        .ImmSrc(ImmSrc),
        .out(ImmExt_REG)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_IMM(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(ImmExt_REG),
        .q(ImmExt)
    );

    mux mux_alu(
        .in0(WriteData),
        .in1(ImmExt),
        .sel(ALUSrc_IDEX),
        .d(SrcB)
    );

    alu alu1(
        .SrcA(SrcA),
        .SrcB(SrcB),
        .ALUControl(ALUControl_IDEX),
        .Zero(Zero),
        .ALUResult(ALUResult_Out)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_c(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(ALUResult_Out),
        .q(ALUResult_reg_c)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_d(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d(ALUResult_reg_c),
        .q(ALUResult_reg_d)
    );

    // data_memory dataMem(
    //     .CLK(CLK),
    //     .WE(MemWrite_EXMEM),
    //     .A(ALUResult_reg_c),
    //     .WD(WriteData_EXMEM),
    //     .RD(ReadData_REG)
    // );

    // Fio interno para o stall vindo do barramento
    

    wb_master_interface wb_interface(
        // Lado CPU - Entradas
        .addr_in(ALUResult_reg_c),
        .data_in(WriteData_EXMEM),
        .mem_write(MemWrite_EXMEM),
        .mem_read(ResultSrc_EXMEM), // Se for Load, ativa leitura no barramento

        // Lado Wishbone - Ligando nas portas de SAÍDA do riscv_tcc
        .adr_o(adr_o),
        .dat_o(dat_o),
        .we_o(we_o),
        .stb_o(stb_o),
        .cyc_o(cyc_o),

        // Retorno do Barramento - Ligando nas portas de ENTRADA do riscv_tcc
        .dat_i(dat_i),
        .ack_i(ack_i),

        // Controle de Pipeline
        .stall_o(stall_wb),
        .data_out_wb(ReadData_REG) // O dado lido volta para o ReadData_REG
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_DATA_MEMORY(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),//talvez não precise aqui
        .d(ReadData_REG),
        .q(ReadData)
    );

    mux mux_ALU_MEM(
        .in0(ALUResult_reg_d),
        .in1(ReadData),
        .sel(ResultSrc_MEMWB),
        .d(Result)
    );

    control ctrl1(
        .PCSrc(PCSrc),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .ALUControl(ALUControl),
        .ALUSrc(ALUSrc),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .op(Instr[6:0]),
        .funct3(Instr[14:12]),
        .funct7(Instr[30]),
        .Zero(Zero),
        .Jump(jumpFlag),
        .jumpAddress(jumpAddress),
        .Branch(branchFlag)
    );

    register#(
        .N(16)
    ) reg_ctrl_IDEX(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d({PCSrc, 
            ResultSrc, 
            MemWrite, 
            ALUControl, 
            ALUSrc, 
            ImmSrc, 
            RegWrite,
            Instr[11:7],
            branchFlag}),
        .q({PCSrc_IDEX, 
            ResultSrc_IDEX, 
            MemWrite_IDEX, 
            ALUControl_IDEX, 
            ALUSrc_IDEX, 
            ImmSrc_IDEX, 
            RegWrite_IDEX,
            Instr_CTRL_IDEX,
            branchFlag_IDEX})
    );

    register#(
        .N(15)
    ) reg_ctrl_EXMEM(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d({PCSrc_IDEX, 
            ResultSrc_IDEX, 
            MemWrite_IDEX, 
            ALUControl_IDEX, 
            ALUSrc_IDEX, 
            ImmSrc_IDEX, 
            RegWrite_IDEX,
            Instr_CTRL_IDEX}),
        .q({PCSrc_EXMEM, 
            ResultSrc_EXMEM, 
            MemWrite_EXMEM, 
            ALUControl_EXMEM, 
            ALUSrc_EXMEM, 
            ImmSrc_EXMEM, 
            RegWrite_EXMEM,
            Instr_CTRL_EXMEM})
    );

    register#(
        .N(15)
    ) reg_ctrl_MEMWB(
        .CLK(CLK),
        .rst(rst),
        .en(!stall_wb),
        .d({PCSrc_EXMEM, 
            ResultSrc_EXMEM, 
            MemWrite_EXMEM, 
            ALUControl_EXMEM, 
            ALUSrc_EXMEM, 
            ImmSrc_EXMEM, 
            RegWrite_EXMEM,
            Instr_CTRL_EXMEM}),
        .q({PCSrc_MEMWB, 
            ResultSrc_MEMWB, 
            MemWrite_MEMWB, 
            ALUControl_MEMWB, 
            ALUSrc_MEMWB, 
            ImmSrc_MEMWB, 
            RegWrite_MEMWB,
            Instr_CTRL_MEMWB})
    );

endmodule

/*
FLUSH
 Nao escrever na memoria
 Resetar a flag de branch (caso de dois branches em sequencia)
*/