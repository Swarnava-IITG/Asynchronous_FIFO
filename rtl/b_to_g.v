module b_to_g  #(parameter ADDR_SIZE = 4) (
    input [ADDR_SIZE:0] b,
    output [ADDR_SIZE:0] g
);
    
    assign g = (b>>1) ^ b;

endmodule