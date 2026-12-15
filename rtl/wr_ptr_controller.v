module wr_ptr_controller #(parameter ADDR_SIZE = 4)(
    input wr_en, wr_clk, rst,
    input [ADDR_SIZE:0] rd_ptr_gray,
    output full,
    output [ADDR_SIZE-1:0] wr_ptr_mem,
    output reg [ADDR_SIZE:0] wr_ptr_gray
);
    
    reg [ADDR_SIZE:0] wr_ptr;

    assign wr_ptr_mem = wr_ptr[ADDR_SIZE-1:0];
    assign full = {~wr_ptr_gray[ADDR_SIZE:ADDR_SIZE-1], wr_ptr_gray[ADDR_SIZE-2:0]} == rd_ptr_gray;

    wire [ADDR_SIZE:0] wr_ptr_incremented, wr_ptr_gray_incremented;
    assign wr_ptr_incremented = wr_ptr + 1;
    b_to_g #(.ADDR_SIZE(ADDR_SIZE)) b2g (.b(wr_ptr_incremented), .g(wr_ptr_gray_incremented));

    always @(posedge wr_clk or negedge rst) begin
        if(!rst) begin
            wr_ptr <= 0;
            wr_ptr_gray <= 0;
        end
        else if(wr_en && ~full) begin
            wr_ptr <= wr_ptr_incremented;
            wr_ptr_gray <= wr_ptr_gray_incremented;
        end
    end

endmodule