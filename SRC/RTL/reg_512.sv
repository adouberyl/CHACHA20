`timescale 1ns/1ps

module reg_512
 import chacha_pck :: *; 
 (
 input state_t keystream_i,
 input logic clock_i,
 input logic resetb_i, 
 input logic reg_sel_i,
 output logic [511:0] keystream_o
);

logic [511:0] keystream_s;

always_comb begin //generate
   for (int i=0; i<16; i++)begin 
     for (int j=0; j< 32; j++)begin
	     keystream_s [i*32+j] = keystream_i[i][j];
     end
   end
end


always_ff @(posedge clock_i or negedge resetb_i) begin : seq_0; 
 if (resetb_i == 1'b0)
    keystream_o <= '{default:1'b0};
  else if (reg_sel_i == 1'b1)
	   keystream_o <= keystream_s;
 end : seq_0
 
endmodule : reg_512

