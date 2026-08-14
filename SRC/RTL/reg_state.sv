`timescale 1ns/1ps

module reg_state
 import chacha_pck :: *; 
 (
 input state_t state_i,
 output state_t state_o,
 input logic clock_i,
 input logic resetb_i, 
 input logic reg_sel_i
);

always_ff @(posedge clock_i or negedge resetb_i) begin : seq_0;
 if (resetb_i == 1'b0)
    state_o <= '{default:32'h0}; // si front montant de l'horloge et reset à l'état bas actif alors réinitialiser l'état de sortie
 else if (reg_sel_i == 1'b1) // si font montant de l'horloge et reset à l'état haut inactif
	   state_o <= state_i;
 end : seq_0
endmodule : reg_state
