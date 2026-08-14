`timescale 1ns/1ps

module reg_state_tb
 import chacha_pck :: *;
 ();
 
 state_t state_i_s;
 state_t state_o_s;
 logic clock_s;
 logic resetb_s;
 logic reg_sel_s;
 
 reg_state DUT(
   .state_i(state_i_s),
   .state_o(state_o_s),
   .clock_i(clock_s),
   .resetb_i(resetb_s),
   .reg_sel_i(reg_sel_s)
 );
 
 initial clock_s = 1'b0;
 always #5 clock_s = ~clock_s;
 
 initial begin
 // initialisation
   resetb_s = 1'b0; // état actif
   reg_sel_s = 1'b0;
   state_i_s = '{default:32'h0};
   
   #15 // à partir du deuxième front montant
   
   resetb_s = 1'b1;
   
   #10 // à partir du troisième
   
   reg_sel_s = 1'b0;
   for (int i =0; i<16; i++) begin
   state_i_s[i] = 32'h01234567; //valeur test
   end
   
   #10
   
   reg_sel_s = 1'b1; // test de reg_sel_s actif
   
   #10
   
   reg_sel_s = 1'b0; // test de reg_sel_s inactif
   
   #10
   for (int i =0; i<16; i++) begin
   state_i_s[i] = 32'h89abcdef;
   end
   
   #10
   
   resetb_s= 1'b0; //test de resetb_s
   
 end
 
endmodule : reg_state_tb
