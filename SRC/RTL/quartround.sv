 `timescale 1ns/1ps
 
module quarterround(
		input logic [31:0] a_i,
		input logic [31:0] b_i,
		input logic [31:0] c_i,
		input logic [31:0] d_i,
		output logic [31:0] a_o,
		output logic [31:0] b_o,
		output logic [31:0] c_o,
		output logic [31:0] d_o
		);

		logic [31:0] n1_s ; //n1_s fil qui va de sum_o de ARX1 vers augend_i de ARX 4 
		logic [31:0] n2_s ; //n2_s fil qui va de shift_o de ARX1 vers addend_i de ARX2 et XOR de ARX3
		logic [31:0] n3_s ; // n3_S fil qui va de sum_o de ARX2 vers augend_i de ARX3
		logic [31:0] n4_s ; //n4_s fil qui va de shift_o de ARX 2 vers XOR de ARX4
		logic [31:0] a_s; // a_s fil pour a_o
		logic [31:0] b_s; // b_s fil pour b_o
		logic [31:0] c_s; // c_s fil pour c_o
		logic [31:0] d_s; // d_s fil pour d_o et qui va dans augend_i de ARX4
		
ARX #(.nb_bits(16)) ARX1 ( // rotation de paramètre 16
.augend_i(a_i),
.addend_i(b_i),
.xor_i(d_i),
.sum_o(n1_s),  
.shift_o(n2_s) 
);

ARX #(.nb_bits(12)) ARX2 ( // rotation de paramètre 12
.augend_i(c_i),
.addend_i(n2_s),
.xor_i(b_i),
.sum_o(n3_s),
.shift_o(n4_s) 
);

ARX #(.nb_bits(8)) ARX3 ( // rotation de paramètre 8
.augend_i(n1_s),
.addend_i(n4_s),
.xor_i(n2_s),
.sum_o(a_s),
.shift_o(d_s)
);


ARX #(.nb_bits(7)) ARX4 ( // rotation de paramètre 7
.augend_i(n3_s),
.addend_i(d_s),
.xor_i(n4_s),
.sum_o(c_s),
.shift_o(b_s)
);

assign a_o = a_s;
assign b_o = b_s;
assign c_o = c_s;
assign d_o = d_s;

endmodule : quarterround


		

