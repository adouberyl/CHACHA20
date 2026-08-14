package chacha_pck;

typedef logic[0:15][31:0] state_t; // 16*32 bits

typedef enum logic {
        LEFT_SHIFT  = 1'b0,  // Décalage à gauche (rounds impairs, de 1 jusqu'à 20)
        RIGHT_SHIFT = 1'b1   // Décalage à droite (rounds pairs, de 1, jusqu'à 20)
    } rotation_t;
    
typedef enum {Idle, Init_cpt, Round_colonne, Round_diagonale, Add, Wait_slice, Xor, Xor_done, End} state_fsm; // noms à modifier pt

endpackage : chacha_pck
