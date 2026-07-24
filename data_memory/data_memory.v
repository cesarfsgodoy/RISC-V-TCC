`timescale 1ns / 100ps

module data_memory(
    input  wire        CLK,
    input  wire        WE,
    input  wire [31:0] A,
    input  wire [31:0] WD,
    output reg  [31:0] RD
);

    reg [31:0] mem [0:4095]; 

    always @(posedge CLK) begin
        if (WE) begin
            mem[A] <= WD;
        end
        RD <= mem[A]; 
    end
	 
	//initial begin
		//$readmemh("C:/tcc/riscv_tcc/data_memory/memory_test_init.txt", mem);
	//end
	
	 //initial begin
		//$readmemh("C:/tcc/riscv_tcc/data_memory/uart_test_init.txt", mem);
	 //end

endmodule