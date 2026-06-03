`timescale 1ns / 100ps

module pc (
    PC, flush_INST_CTRL_ID,
    CLK, rst, en, branchFlag, zeroFlag, jumpFlag, PCTarget
);
    input   wire        CLK;
    input   wire        rst;
    input   wire        en;
    input   wire        branchFlag;
    input   wire        zeroFlag;
    input   wire        jumpFlag;
    // input   wire [31:0] jumpAddress;
    // input   wire [31:0] branchOffset;
    input   wire [31:0] PCTarget;
    output  wire [31:0] PC;
    output  wire        flush_INST_CTRL_ID;
    wire out_and, out_or;
    wire [31:0] PCPlus4, mux_out;
    and and1(out_and, branchFlag, zeroFlag);
    or or1(out_or, out_and, jumpFlag);

    assign flush_INST_CTRL_ID = out_or;

    // mux_4 pc_mux (
    //     .in0(32'd4),
    //     .in1(jumpAddress),
    //     .in2(branchOffset),
    //     .in3(branchOffset),
    //     .sel({out_and, jumpFlag}),
    //     .d(mux_out)
    // );

    adder somaPlus4(
        .a_in(32'd4),
        .b_in(PC),
        .car_in(1'b0),
        .result(PCPlus4),
        .car_out()
    );

    mux pc_mux (
        .in0(PCPlus4),
        .in1(PCTarget),
        .sel(out_or),
        .d(mux_out)
    );

    register#(
        .N(32)
    ) reg1(
        .CLK(CLK),
        .rst(rst),
        .en(en),
        .d(mux_out),
        .q(PC)
    );
endmodule