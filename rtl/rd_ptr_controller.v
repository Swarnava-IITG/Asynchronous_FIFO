module rd_ptr_controller #(parameter ADDR_SIZE = 4)(
    input rd_en, rd_clk, rst,
    input [ADDR_SIZE:0] wr_ptr_gray,
    output empty,
    output [ADDR_SIZE-1:0] rd_ptr_mem,
    output reg [ADDR_SIZE:0] rd_ptr_gray
);
    
    reg [ADDR_SIZE:0] rd_ptr;

    assign rd_ptr_mem = rd_ptr[ADDR_SIZE-1:0];
    assign empty = wr_ptr_gray == rd_ptr_gray;

    wire [ADDR_SIZE:0] rd_ptr_incremented, rd_ptr_gray_incremented;
    assign rd_ptr_incremented = rd_ptr + 1;
    b_to_g #(.ADDR_SIZE(ADDR_SIZE)) b2g(.b(rd_ptr_incremented), .g(rd_ptr_gray_incremented));

    always @(posedge rd_clk or negedge rst) begin
        if(!rst) begin
            rd_ptr <= 0;
            rd_ptr_gray <= 0;
        end
        else if(rd_en && ~empty) begin
            rd_ptr <= rd_ptr_incremented;
            rd_ptr_gray <= rd_ptr_gray_incremented;
        end
    end

endmodule