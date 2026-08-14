`timescale 1ns/1ps

module mux_init_tb
    import chacha_pck::*;
();

    state_t init_state_s;     // État initial
    state_t retro_state_s; // Retroaction du bloc de calcul
    logic init_s;            // 0 = init et 1 = retroaction
    state_t state_s;
    
    mux_init DUT(
     .init_state_i(init_state_s),
     .retro_state_i(retro_state_s),
     .init_i(init_s),
     .state_o(state_s)
    );
    
    initial begin
    // vecteur test
    for (int i=0; i<16; i++) begin
     init_state_s[i]= 32'h01234567;
     retro_state_s[i]= 32'h89abcdef;
    end
    
    init_s=1'b0;
    
    #5
    
    init_s=1'b1;
    end

endmodule : mux_init_tb
