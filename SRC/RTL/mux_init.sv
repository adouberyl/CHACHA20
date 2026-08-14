`timescale 1ns/1ps

module mux_init
    import chacha_pck::*;
(
    input  state_t init_state_i,     // État initial 
    input  state_t retro_state_i, // Retroaction du bloc de calcul
    input  logic   init_i,            // 0 = init et 1 = retroaction
    output state_t state_o
);

    always_comb begin
        if (init_i == 1'b0) begin
            state_o = init_state_i;
        end else begin
            state_o = retro_state_i;
        end
    end

endmodule : mux_init

