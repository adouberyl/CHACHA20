`timescale 1ns/1ps

module chacha20_top
 import chacha_pck ::*;
(
 input logic clock_i,
 input logic resetb_i,
 input logic start_i,
 input logic [127:0] data_i,
 input logic data_valid_i,
 input logic [255:0] key_i,
 input logic [95:0] nonce_i,
 output logic end_o,
 output logic [127:0] cipher_o,
 output logic cipher_valid_o
);

logic [4:0] cpt_s; //fsm<-compteur
logic en_cpt_s; //fsm->compteur
logic init_cpt_s; //fsm->compteur
logic init_s; //fsm->chacha_bloc
rotation_t rotation_s;//fsm->chacha_bloc
logic reg_sel_s;//fsm ->reg_state/reg_512

state_t state_s; // état initial 

state_t keystream_s_i;
logic [511:0] keystream_s_o;
logic [127:0] mux_to_xor_s;

logic [127:0] cipher_s;
logic cipher_valid_s;

FSM fsm(
 .clock_i(clock_i),
 .resetb_i(resetb_i),
 .start_i(start_i),
 .data_valid_i(data_valid_i),
 .cpt_i(cpt_s),
 .en_cpt_o(en_cpt_s),
 .init_cpt_o(init_cpt_s),
 .cipher_valid_o(cipher_valid_s),
 .end_o(end_o),
 .init_o(init_s),
 .rotation_o(rotation_s),
 .reg_sel_o(reg_sel_s)
);

compteur_init cpt(
 .clock_i(clock_i),
 .resetb_i(resetb_i),
 .en_i(en_cpt_s),
 .init_i(init_cpt_s),
 .cpt_o(cpt_s)
);

chacha_bloc bloc(
 .clock_i(clock_i),
 .resetb_i(resetb_i),
 .init_state_i(state_s),
 .init_i(init_s),
 .rotation_i(rotation_s),
 .reg_sel_i(reg_sel_s),
 .keystream_o(keystream_s_i)
);

reg_512 reg_512(
 .keystream_i(keystream_s_i),
 .clock_i(clock_i),
 .resetb_i(resetb_i),
 .reg_sel_i(reg_sel_s),
 .keystream_o(keystream_s_o)
);

 logic [127:0] constant_s; //pour construire l'état initial
 logic [31:0] block_s; //compteur de bloc initial
 
 assign constant_s = 128'h6b20657479622d323320646e61707865; 
 assign block_s = 32'h00000001;
 
//Construction de l'état initial
 always_comb begin
  state_s[0] = constant_s[31:0];
  state_s[1] = constant_s[63:32];
  state_s[2]= constant_s[95:64];
  state_s[3] = constant_s[127:96];
  state_s[4] = key_i[31:0];
  state_s[5] = key_i[63:32];
  state_s[6] = key_i[95:64];
  state_s[7] = key_i[127:96];
  state_s[8] = key_i[159:128];
  state_s[9] = key_i[191:160];
  state_s[10] = key_i[223:192];
  state_s[11] = key_i[255:224];
  state_s[12] = block_s;
  state_s[13] = nonce_i[31:0];
  state_s[14] = nonce_i[63:32];
  state_s[15] = nonce_i[95:64];
 end

//Construction de MUX 

 always_comb begin
  case (cpt_s)
   5'h0: mux_to_xor_s = keystream_s_o[127:0];
   5'h1: mux_to_xor_s = keystream_s_o[255:128];
   5'h2: mux_to_xor_s = keystream_s_o[383:256];
   default : mux_to_xor_s = 128'h0;
  endcase
 end

//Construction du Cipher

 always_comb begin
  if (cipher_valid_s == 1'b1) begin
    cipher_s = mux_to_xor_s ^ data_i;
  end 
 end

 assign cipher_o = cipher_s;
 assign cipher_valid_o = cipher_valid_s;

endmodule : chacha20_top
