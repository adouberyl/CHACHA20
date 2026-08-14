`timescale 1ns/1ps

module FSM_tb
  import chacha_pck::*;
();

logic clock_s;
logic resetb_s;
logic start_s;
logic data_valid_s;
logic [4:0]cpt_s;
logic en_cpt_s;
logic init_cpt_s;
logic cipher_valid_s;
logic end_s;
logic init_s;
rotation_t rotation_s;
logic reg_sel_s;

FSM DUT(
  .clock_i(clock_s),
  .resetb_i(resetb_s),
  .start_i(start_s),
  .data_valid_i(data_valid_s),
  .cpt_i(cpt_s),
  .en_cpt_o(en_cpt_s), 
  .init_cpt_o(init_cpt_s),
  .cipher_valid_o(cipher_valid_s),
  .end_o(end_s),
  .init_o(init_s),
  .rotation_o(rotation_s), 
  .reg_sel_o(reg_sel_s)
);

 //simule le compteur    
  always_ff @(posedge clock_s or negedge resetb_s) begin
    if (resetb_s == 1'b0) begin
      cpt_s <= '0;
    end else begin
      if (en_cpt_s== 1'b1) begin
        if (init_cpt_s== 1'b1) begin
          cpt_s <= '0;
        end else cpt_s <= cpt_s + 1;
      end
    end
  end

  initial clock_s = 1'b0;
  always #5 clock_s= ~clock_s;
  
  initial begin
  
	resetb_s = 1'b0;
	start_s = 1'b0;
	data_valid_s = 1'b0;
	
        #15 resetb_s = 1'b1;
        #10;

        @(posedge clock_s); 
        start_s = 1'b1;
        @(posedge clock_s);
        start_s = 1'b0;

        wait(cpt_s == 5'h14);
        
        repeat(3) begin
            #20;
            @(posedge clock_s);
            data_valid_s = 1'b1; // On simule l'arrivée d'une tranche de données
            #20;
            @(posedge clock_s);
            data_valid_s = 1'b0; 
        end
    
        #50;
  end

endmodule : FSM_tb
