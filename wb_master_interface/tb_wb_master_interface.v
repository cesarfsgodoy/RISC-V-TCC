`timescale 1ns / 100ps

module tb_wb_master_interface;

    localparam ADDR_WIDTH = 32;
    localparam DATA_WIDTH = 32;

    reg  [ADDR_WIDTH-1:0] addr_in;
    reg  [DATA_WIDTH-1:0] data_in;
    reg                   mem_write;
    reg                   mem_read;
    reg  [DATA_WIDTH-1:0] dat_i;
    reg                   ack_i;

    wire [ADDR_WIDTH-1:0] adr_o;
    wire [DATA_WIDTH-1:0] dat_o;
    wire                  we_o;
    wire                  stb_o;
    wire                  cyc_o;
    wire                  stall_o;
    wire [DATA_WIDTH-1:0] data_out_wb;

    wb_master_interface #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .addr_in(addr_in),
        .data_in(data_in),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .adr_o(adr_o),
        .dat_o(dat_o),
        .we_o(we_o),
        .stb_o(stb_o),
        .cyc_o(cyc_o),
        .dat_i(dat_i),
        .ack_i(ack_i),
        .stall_o(stall_o),
        .data_out_wb(data_out_wb)
    );

    task check;
        input [256*8-1:0] msg;
        begin
            if (stb_o !== (mem_write || mem_read) ||
                cyc_o !== (mem_write || mem_read) ||
                we_o  !== mem_write ||
                stall_o !== ((mem_write || mem_read) && !ack_i) ||
                adr_o !== addr_in ||
                dat_o !== data_in ||
                data_out_wb !== dat_i) begin
                $display("[FAIL] %0s", msg);
                $display("  addr_in=%h data_in=%h mem_write=%b mem_read=%b dat_i=%h ack_i=%b", addr_in, data_in, mem_write, mem_read, dat_i, ack_i);
                $display("  adr_o=%h dat_o=%h we_o=%b stb_o=%b cyc_o=%b stall_o=%b data_out_wb=%h", adr_o, dat_o, we_o, stb_o, cyc_o, stall_o, data_out_wb);
                $fatal;
            end
            $display("[PASS] %0s", msg);
        end
    endtask

    initial begin

        addr_in    = 32'h0000_1000;
        data_in    = 32'hDEAD_BEEF;
        mem_write   = 1'b0;
        mem_read    = 1'b0;
        dat_i      = 32'h1234_5678;
        ack_i      = 1'b0;
        #1;
        check("idle, sem requisicao");

        mem_read    = 1'b1;
        mem_write   = 1'b0;
        dat_i      = 32'hA5A5_5A5A;
        ack_i      = 1'b0;
        #1;
        check("leitura com stall enquanto ack=0");

        ack_i      = 1'b1;
        #1;
        check("leitura liberada com ack=1");

        mem_read    = 1'b0;
        mem_write   = 1'b1;
        addr_in     = 32'h0000_2000;
        data_in     = 32'hCAFE_BABE;
        dat_i      = 32'hFACE_CAFE;
        ack_i      = 1'b0;
        #1;
        check("escrita com stall enquanto ack=0");

        ack_i      = 1'b1;
        #1;
        check("escrita liberada com ack=1");

        mem_write   = 1'b0;
        mem_read    = 1'b0;
        ack_i       = 1'b1;
        dat_i       = 32'h0BAD_F00D;
        #1;
        check("retorno ao idle");

        $display("Todos os testes passaram.");
        $stop;
    end

endmodule
