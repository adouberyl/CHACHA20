`timescale 1ns/1ps

module matrix_rotation
    import chacha_pck::*; // contient state_t et rottaion_t
(
    input  state_t    state_i,
    input  rotation_t rotation_i,  // LEFT_SHIFT ou RIGHT_SHIFT
    output state_t    state_o
);

    state_t rotation_gauche_s; // matrice avec décalage à gauche des lignes
    
    always_comb begin
        rotation_gauche_s[0]  = state_i[0];
        rotation_gauche_s[1]  = state_i[1];
        rotation_gauche_s[2]  = state_i[2];
        rotation_gauche_s[3]  = state_i[3];
        
        rotation_gauche_s[4]  = state_i[5];   
        rotation_gauche_s[5]  = state_i[6];   
        rotation_gauche_s[6]  = state_i[7];   
        rotation_gauche_s[7]  = state_i[4];   
        
        rotation_gauche_s[8]  = state_i[10];  
        rotation_gauche_s[9]  = state_i[11];  
        rotation_gauche_s[10] = state_i[8];   
        rotation_gauche_s[11] = state_i[9];   
        
        rotation_gauche_s[12] = state_i[15];  
        rotation_gauche_s[13] = state_i[12];  
        rotation_gauche_s[14] = state_i[13]; 
        rotation_gauche_s[15] = state_i[14];  
    end

    
    state_t rotation_droite_s; // matrice avec décalage à droite (pour reinitialiser l'ordre de la matrice)
    
    always_comb begin
        rotation_droite_s[0]  = state_i[0];
        rotation_droite_s[1]  = state_i[1];
        rotation_droite_s[2]  = state_i[2];
        rotation_droite_s[3]  = state_i[3];
        
        rotation_droite_s[4]  = state_i[7];   
        rotation_droite_s[5]  = state_i[4];   
        rotation_droite_s[6]  = state_i[5];   
        rotation_droite_s[7]  = state_i[6];   
        
        rotation_droite_s[8]  = state_i[10];  
        rotation_droite_s[9]  = state_i[11];  
        rotation_droite_s[10] = state_i[8];   
        rotation_droite_s[11] = state_i[9];   
        
        rotation_droite_s[12] = state_i[13];  
        rotation_droite_s[13] = state_i[14]; 
        rotation_droite_s[14] = state_i[15];  
        rotation_droite_s[15] = state_i[12];  
    end


    always_comb begin
        case (rotation_i) // démultiplexeur à deux entrées 
            LEFT_SHIFT:  state_o = rotation_gauche_s;
            RIGHT_SHIFT: state_o = rotation_droite_s;
        endcase
    end

endmodule : matrix_rotation
