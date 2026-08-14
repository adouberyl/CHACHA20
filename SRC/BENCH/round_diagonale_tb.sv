`timescale 1ns/1ps

module round_diagonale_tb
	import chacha_pck :: *; 
	();
	
state_t round_i_s;
state_t round_o_s;

round_diagonale DUT (
	.round_i(round_i_s),
	.round_o(round_o_s)
);

initial begin

	// vecteur test 
	round_i_s[0]= 32'hdf768f7d;
	round_i_s[1]= 32'hcf72de24;
	round_i_s[2]= 32'h6d0b7504;
	round_i_s[3]= 32'h9cc7c200;
	round_i_s[4]= 32'hb51b4034;
	round_i_s[5]= 32'h3f18819b;
	round_i_s[6]= 32'h60a74d6f;
	round_i_s[7]= 32'h2134ec9b;
	round_i_s[8]= 32'hfd8e795e;
	round_i_s[9]= 32'h13d1f2cf;
	round_i_s[10]= 32'h1fb825a2;
	round_i_s[11]= 32'h3c44a0df;
	round_i_s[12]= 32'he8c5efe0;
	round_i_s[13]= 32'hc97103b9;
	round_i_s[14]= 32'h9e145a96;
	round_i_s[15]= 32'h84846cf5;
	
	
end

endmodule : round_diagonale_tb
