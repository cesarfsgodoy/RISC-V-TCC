`timescale 1ns / 100ps

module top_ativ_5(CLK, rst);
    input wire CLK, rst;

    wire        PCSrc;
    wire        PCSrc_REG;
    wire        PCSrc_REG_MEM;
    wire        ResultSrc;
    wire        ResultSrc_REG;
    wire        ResultSrc_REG_MEM;
    wire        MemWrite;
    wire        MemWrite_REG;
    wire        MemWrite_REG_MEM;
    wire [ 2:0] ALUControl;
    wire [ 2:0] ALUControl_REG;
    wire [ 2:0] ALUControl_REG_MEM;
    wire        ALUSrc;
    wire        ALUSrc_REG;
    wire        ALUSrc_REG_MEM;
    wire [ 1:0] ImmSrc;
    wire [ 1:0] ImmSrc_REG;
    wire [ 1:0] ImmSrc_REG_MEM;
    wire        RegWrite;
    wire        RegWrite_REG;
    wire        RegWrite_REG_MEM;

    wire        branchFlag;
    wire        branchFlag_EX;
    wire        jumpFlag;
    wire [31:0] jumpAddress;
    wire        flush_INST_CTRL_ID;
    
    wire [31:0] Instr;
    wire [31:0] Instr_REG;
    wire [ 4:0] Instr_CTRL_IDEX;
    wire [ 4:0] Instr_CTRL_MEMWB;
    wire [31:0] PC;
    wire [31:0] PCNext;
    wire [31:0] PCPlus4;
    wire [31:0] PCTarget;

    wire [31:0] ImmExt;
    wire [31:0] ImmExt_REG;
    wire [31:0] WriteData;
    wire [31:0] SrcA;
    wire [31:0] RD1_REG;
    wire [31:0] RD2_REG;
    wire [31:0] SrcB;
    wire        Zero;
    wire [31:0] ALUResult;
    wire [31:0] ALUResult_REG;
    wire [31:0] ReadData;
    wire [31:0] ReadData_REG;
    wire [31:0] Result;

    wire [ 2:0] funct3_IDEX;

    localparam  DATA_WIDTH = 32;
    localparam  ADDR_WIDTH = 5;
    localparam  REG_COUNT  = 32;

    pc programCounter(
        .CLK(CLK),
        .rst(rst),
        .branchFlag(branchFlag),
        .zeroFlag(Zero),
        .jumpFlag(jumpFlag),
        .jumpAddress(jumpAddress),
        .branchOffset(ImmExt),
        .PC(PC),
        .flush_INST_CTRL_ID(flush_INST_CTRL_ID)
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
        .d(Instr_REG),
        .q(Instr)
    );

    register_file#(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .REG_COUNT(REG_COUNT)
    ) regFile(
        .CLK(CLK),
        .WE3(RegWrite),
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
        .d(RD1_REG),
        .q(SrcA)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_regFileB_IDEX(
        .CLK(CLK),
        .rst(rst),
        .d(RD2_REG),
        .q(WriteData)
    );

    extend ext1(
        .in(Instr[31:7]),
        .ImmSrc(ImmSrc_REG),
        .out(ImmExt_REG)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_IMM(
        .CLK(CLK),
        .rst(rst),
        .d(ImmExt_REG),
        .q(ImmExt)
    );

     control_2 ctrl1(
        .PCSrc(PCSrc_REG),
        .ResultSrc(ResultSrc_REG),
        .MemWrite(MemWrite_REG),
        .ALUControl(ALUControl_REG),
        .ALUSrc(ALUSrc_REG),
        .ImmSrc(ImmSrc_REG),
        .RegWrite(RegWrite_REG),
        .op(Instr[6:0]),
        .funct3(Instr[14:12]),
        .funct7(Instr[30]),
        .Zero(Zero),
        .Jump(jumpFlag),
        .jumpAddress(jumpAddress),
        .Branch(branchFlag_EX)
    );

    register#(
        .N(19)
    ) reg_ctrl_IDEX(
        .CLK(CLK),
        .rst(rst),
        .d({PCSrc_REG, 
            ResultSrc_REG, 
            MemWrite_REG, 
            ALUControl_REG, 
            ALUSrc_REG, 
            ImmSrc_REG, 
            RegWrite_REG,
            Instr[11:7],
            branchFlag_EX,
            Instr[14:12]}),
        .q({PCSrc_REG_MEM, 
            ResultSrc_REG_MEM, 
            MemWrite_REG_MEM, 
            ALUControl_REG_MEM, 
            ALUSrc_REG_MEM, 
            ImmSrc_REG_MEM, 
            RegWrite_REG_MEM,
            Instr_CTRL_IDEX,
            branchFlag,
            funct3_IDEX})
    );

    register#(
        .N(15)
    ) reg_ctrl_MEMWB(
        .CLK(CLK),
        .rst(rst),
        .d({PCSrc_REG_MEM, 
            ResultSrc_REG_MEM, 
            MemWrite_REG_MEM, 
            ALUControl_REG_MEM, 
            ALUSrc_REG_MEM, 
            ImmSrc_REG_MEM, 
            RegWrite_REG_MEM,
            Instr_CTRL_IDEX}),
        .q({PCSrc, 
            ResultSrc, 
            MemWrite, 
            ALUControl, 
            ALUSrc, 
            ImmSrc, 
            RegWrite,
            Instr_CTRL_MEMWB})
    );

    mux mux_alu(
        .in0(WriteData),
        .in1(ImmExt),
        .sel(ALUSrc_REG_MEM),
        .d(SrcB)
    );

    alu alu1(
        .SrcA(SrcA),
        .SrcB(SrcB),
        .ALUControl(ALUControl_REG_MEM),
        .Zero(Zero),
        .ALUResult(ALUResult_REG)
    );

    register#(
        .N(DATA_WIDTH)
    ) reg_alu_EX(
        .CLK(CLK),
        .rst(rst),
        .d(ALUResult_REG),
        .q(ALUResult)
    );

    adder somaTarget(
        .a_in(PC),
        .b_in(ImmExt),
        .car_in(1'b0),
        .result(PCTarget),
        .car_out()
    );

    // data_memory dataMem(
    //     .CLK(CLK),
    //     .WE(MemWrite_REG_MEM),
    //     .A(ALUResult_REG),
    //     .WD(WriteData),
    //     .RD(ReadData_REG)
    // );

    memTopo32LittleEndian #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDRESS_WIDTH(4)
    )
    dataMem (
        .clk(CLK),                          //! Clock
        .size(funct3_IDEX[1:0]),            //! funct3 [1:0] 00: byte, 01: half, 10: word
        .addr(ALUResult_REG[3:0]),               //! Endereco
        .din(WriteData),                    //! Entrada de dados
        .sign_ext(funct3_IDEX[2]),          //funct3[2]
        .writeEnable(MemWrite_REG_MEM),     //! Habilita escrita (vem do controle)
        .dout(ReadData_REG)                 //! Saida de dados
    );

    // memTopo32LittleEndian #(
    //     .DATA_WIDTH(DATA_WIDTH),
    //     .ADDRESS_WIDTH(ADDRESS_WIDTH)
    // ) dataMem(
    //     .clk(CLK),
    //     .size(size),
    //     .addr(addr),
    //     .din(din),
    //     .sign_ext(sign_ext),
    //     .writeEnable(writeEnable),
    //     .dout(dout)
    // );

    register#(
        .N(DATA_WIDTH)
    ) reg_DATA_MEMORY(
        .CLK(CLK),
        .rst(rst),
        .d(ReadData_REG),
        .q(ReadData)
    );

    mux mux_ALU_MEM(
        .in0(ALUResult),
        .in1(ReadData),
        .sel(ResultSrc),
        .d(Result)
    );

endmodule

/*
FLUSH
 Nao escrever na memoria
 Resetar a flag de branch (caso de dois branches em sequencia)
*/