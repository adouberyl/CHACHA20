`timescale 1ns/1ps

module FSM //FSM_Moore
  import chacha_pck::*; // contient state_fsm et rotation_t
(
  input logic clock_i,
  input logic resetb_i,
  input logic start_i,
  input logic data_valid_i,
  input logic [4:0]cpt_i,
  output logic en_cpt_o, 
  output logic init_cpt_o,
  output logic cipher_valid_o,
  output logic end_o,
  output logic init_o,
  output rotation_t rotation_o, 
  output logic reg_sel_o
);


state_fsm current_state, next_state;

// passe à l'état d'après à chaque coup d'horloge et à l'état initial si reseb_i est actif
always_ff @(posedge clock_i or negedge resetb_i) 
 begin : seq_0
  if (resetb_i == 1'b0)
   current_state <= Idle;
  else current_state <=next_state;
 end : seq_0
 
//processus combinatoire pour les entrées (transitions)
always_comb begin : comb_0
 case (current_state)
  Idle:
  begin
  if (start_i == 1'b1) next_state = Init_cpt;
  else next_state = Idle;
  end 
  
  Init_cpt:
  begin
  next_state = Round_colonne;
  end
  
  Round_colonne:
  begin
  next_state = Round_diagonale;
  end
  
  Round_diagonale:
  begin
  if (cpt_i == 5'h13) next_state = Add; // si cpt_i = 20; à expliquer dans le rapport que c'est pas h14 (enable)
  else next_state = Round_colonne;
  end
  
  Add:
  begin
  next_state = Wait_slice;
  end
  
  Wait_slice:
  begin
  if (data_valid_i ==1'b1) next_state = Xor;
  else next_state = Wait_slice;
  end
  
  Xor:
  begin
  if (data_valid_i == 1'b1) next_state =  Xor; 
  else next_state = Xor_done;
  end
  
  Xor_done:
  begin
  if (cpt_i == 5'h2) next_state = End; // à détailler à chaque étape
  else next_state = Wait_slice;
  end
  
  End:
  begin
  next_state = Idle;
  end
  
  default : next_state = Idle;
 endcase
end : comb_0

//processus combinatoire pour les sorties
always_comb begin : comb_1

  end_o = 1'b0;
  en_cpt_o=1'b0;
  init_cpt_o= 1'b0;
  reg_sel_o= 1'b0;
  rotation_o = LEFT_SHIFT; //round_colonne
  init_o= 1'b0;
  cipher_valid_o= 1'b0;

  case (current_state)
  
  Idle :
  ;
  
  Init_cpt: 
  begin
  init_cpt_o=1'b1;
  en_cpt_o=1'b1;
  reg_sel_o=1'b1;
  end
  
  Round_colonne: //explication de la valeur de rotation_o dans le rapport
  begin
  init_o=1'b1;
  en_cpt_o=1'b1;
  reg_sel_o=1'b1;
  rotation_o=RIGHT_SHIFT;
  end
  
  Round_diagonale: //explication de la valeur de rotation_o dans le rapport
  begin
  init_o=1'b1;
  en_cpt_o=1'b1;
  reg_sel_o=1'b1;
  rotation_o=LEFT_SHIFT;
  end
  
  Add: 
  begin
  end_o=1'b1;
  en_cpt_o= 1'b1;
  init_cpt_o= 1'b1;
  end
  
  Wait_slice: // explication des valeurs de sorties dans le rapport
  begin
  cipher_valid_o = 1'b0; 
  reg_sel_o = 1'b0;
  en_cpt_o =1'b0; 
  end
  
  Xor: 
  begin
  cipher_valid_o = 1'b1; 
  end 
    
  Xor_done:
  begin
  en_cpt_o =1'b1; // explication dans le rapport
  end
  
  End: 
  begin
  en_cpt_o=1'b1;
  init_cpt_o=1'b1;
  end
  
  default :
  begin
  end_o = 1'b0;
  en_cpt_o=1'b0;
  init_cpt_o= 1'b0;
  reg_sel_o= 1'b0;
  rotation_o = LEFT_SHIFT;
  init_o= 1'b0;
  cipher_valid_o= 1'b0;
  end
 endcase
end : comb_1

endmodule : FSM
