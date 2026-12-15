module memory #(parameter WIDTH = 8, parameter ADDR_SIZE = 4) (
    input wr_clk, rd_clk, wr_en, rd_en,
    input [ADDR_SIZE-1:0] wr_ptr, rd_ptr,
    input [WIDTH-1:0] wr_data, 
    output reg [WIDTH-1:0] rd_data
);

    reg [WIDTH-1:0] reg_bank[0:(1<<ADDR_SIZE)-1];

    always @(posedge wr_clk) begin
        if(wr_en) reg_bank[wr_ptr] <= wr_data;
    end

    always @(posedge rd_clk) begin
        if(rd_en) rd_data <= reg_bank[rd_ptr];
    end
    
endmodule