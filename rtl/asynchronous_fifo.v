module asynchronous_fifo #(parameter WIDTH = 8, ADDR_SIZE = 4) (
    input wr_clk, rd_clk, wr_en, rd_en, wr_rst, rd_rst,
    input [WIDTH-1:0] wr_data,
    output [WIDTH-1:0] rd_data,
    output full,empty
);
    
    wire wr_en_mem, rd_en_mem;
    assign wr_en_mem = wr_en & (~full);
    assign rd_en_mem = rd_en & (~empty);

    wire [ADDR_SIZE-1:0] wr_ptr_mem, rd_ptr_mem;

    wire [ADDR_SIZE:0] wr_ptr_gray_wr_clk, wr_ptr_gray_rd_clk, rd_ptr_gray_wr_clk, rd_ptr_gray_rd_clk, intermediate_wr, intermediate_rd;

    wr_ptr_controller #(.ADDR_SIZE(ADDR_SIZE)) wpc(.wr_en(wr_en), .wr_clk(wr_clk), .rst(wr_rst), .rd_ptr_gray(rd_ptr_gray_wr_clk), 
                                                   .full(full), .wr_ptr_mem(wr_ptr_mem), .wr_ptr_gray(wr_ptr_gray_wr_clk));

    rd_ptr_controller #(.ADDR_SIZE(ADDR_SIZE)) rpc(.rd_en(rd_en), .rd_clk(rd_clk), .rst(rd_rst), .wr_ptr_gray(wr_ptr_gray_rd_clk), 
                                                   .empty(empty), .rd_ptr_mem(rd_ptr_mem), .rd_ptr_gray(rd_ptr_gray_rd_clk));

    memory #(.WIDTH(WIDTH), .ADDR_SIZE(ADDR_SIZE)) mem (.wr_clk(wr_clk), .rd_clk(rd_clk), .wr_en(wr_en_mem), .rd_en(rd_en_mem), .wr_ptr(wr_ptr_mem),
                                                        .rd_ptr(rd_ptr_mem), .wr_data(wr_data), .rd_data(rd_data));

    d_ff #(.ADDR_SIZE(ADDR_SIZE)) d0(.clk(wr_clk), .rst(wr_rst), .d(rd_ptr_gray_rd_clk), .q(intermediate_wr));
    d_ff #(.ADDR_SIZE(ADDR_SIZE)) d1(.clk(wr_clk), .rst(wr_rst), .d(intermediate_wr), .q(rd_ptr_gray_wr_clk));

    d_ff #(.ADDR_SIZE(ADDR_SIZE)) d2(.clk(rd_clk), .rst(rd_rst), .d(wr_ptr_gray_wr_clk), .q(intermediate_rd));
    d_ff #(.ADDR_SIZE(ADDR_SIZE)) d3(.clk(rd_clk), .rst(rd_rst), .d(intermediate_rd), .q(wr_ptr_gray_rd_clk));

endmodule