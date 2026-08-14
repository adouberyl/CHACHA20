`timescale 1ns/1ps

module chacha_bloc
 import chacha_pck::*; // contient l'état state_t
(
  input logic clock_i,
  input logic resetb_i, // toujours reset sur circuits sequnetiels
  input state_t init_state_i,
  input logic init_i,
  input rotation_t rotation_i, //imput shift_op ...
  input logic reg_sel_i,
  output state_t keystream_o
);

state_t mux_to_round_s; // fil qui va du MUX Init vers Round
state_t round_to_matrix_s; // fil qui va de Round vers Matrix Rotation
state_t matrix_to_reg_s; // fil qui va de Matrix Rotation vers Reg
state_t reg_o_s; //fil qui sort du reg_state 
state_t init_state_saved_s; // fil qui sauvegarde la valeur de l'état initial pour le calcul du keystream

mux_init MUX(
 .init_state_i(init_state_i),
 .retro_state_i(reg_o_s),
 .init_i(init_i),
 .state_o(mux_to_round_s)
);

round_colonne ROUND(
 .round_i(mux_to_round_s),
 .round_o(round_to_matrix_s)
);


matrix_rotation MATRICE(
 .state_i(round_to_matrix_s),
 .state_o(matrix_to_reg_s),
 .rotation_i(rotation_i)
);

reg_state REGISTRE(
 .state_i(matrix_to_reg_s),
 .state_o(reg_o_s),
 .clock_i(clock_i),
 .resetb_i(resetb_i),
 .reg_sel_i(reg_sel_i)
);

//enregistre ou réinitialise la valeur initiale
always_ff @(posedge clock_i or negedge resetb_i) begin
    if (resetb_i==0) begin // si le reset est actif, la valeur initiale enregistrée est nulle
        init_state_saved_s <= '{default:32'b0};
    end 
    else if (init_i==0) begin //si le multiplexeur d'entrée laisse passer le signal initial
        init_state_saved_s <= init_state_i;
    end
end

always_comb begin //generate
   for (int i=0; i<16; i++) begin
     keystream_o[i] = reg_o_s[i] + init_state_saved_s[i];
   end
end

endmodule : chacha_bloc
