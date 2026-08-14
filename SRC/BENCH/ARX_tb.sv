`timescale 1ns/1ps

module ARX_tb();

	logic [31:0] augend_s;
	logic [31:0] addend_s;
	logic [31:0] xor_s;
	logic [31:0] sum_s;
	logic [31:0] shift_s;
	
 ARX #(.nb_bits(7)) DUT( // nb_bits = 7
 	.augend_i(augend_s),
 	.addend_i(addend_s),
 	.xor_i(xor_s),
 	.sum_o(sum_s),
 	.shift_o(shift_s)
 );
	
	initial begin
	 // 1er vecteur test
	 augend_s = 32'h01234567;
	 addend_s = 32'h77777777;
	 xor_s = 32'h01020304;
	 
	 #10
	 
	 //2è vecteur test 10 ns plus tard
	 augend_s = 32'hF2E1A126;
	 addend_s=32'h2B3E4456;
	 xor_s= 32'h12B7F568;
	end

endmodule : ARX_tb
