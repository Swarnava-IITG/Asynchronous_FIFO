module d_ff #(parameter ADDR_SIZE = 4) (
    input clk,rst,
    input [ADDR_SIZE:0] d,
    output reg [ADDR_SIZE:0] q
);

    always @(posedge clk or negedge rst) begin
        if(!rst) q <= 0;
        else q <= d;
    end
    
endmodule