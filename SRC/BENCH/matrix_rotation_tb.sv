`timescale 1ns/1ps

module matrix_rotation_tb
 import chacha_pck::*;
 ();
 
 state_t state_i_s;
 rotation_t rotation_s;
 state_t state_o_s;
 
 state_t state_test;
 
 matrix_rotation DUT(
  .state_i(state_i_s),
  .rotation_i(rotation_s),
  .state_o(state_o_s)
 );
 
 initial begin
 // vecteur test
 for (int i=0; i<16; i++) begin
  state_i_s[i] =32'(i); // permet de coder i sur 32 bits
 end
 
 #10
 
 rotation_s= LEFT_SHIFT; //round_colonne
 
 #10
 
 rotation_s = RIGHT_SHIFT; //round_diagonale
 end


endmodule : matrix_rotation_tb
