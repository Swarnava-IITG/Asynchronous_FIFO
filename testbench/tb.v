`timescale 1ns / 1ps

module tb;

    parameter WIDTH = 8, ADDR_SIZE = 4;

    reg wr_clk, rd_clk, wr_en, rd_en, wr_rst, rd_rst;
    reg [WIDTH-1:0] wr_data;

    wire full, empty;
    wire [WIDTH-1:0] rd_data;

    integer i=0,j=0,writes=0,reads=0,wrote=0,read=0;

    asynchronous_fifo #(.WIDTH(WIDTH), .ADDR_SIZE(ADDR_SIZE)) uut (
        .wr_clk(wr_clk), 
        .rd_clk(rd_clk), 
        .wr_en(wr_en), 
        .rd_en(rd_en), 
        .wr_rst(wr_rst), 
        .rd_rst(rd_rst), 
        .wr_data(wr_data), 
        .rd_data(rd_data), 
        .full(full), 
        .empty(empty)
    );

    always #5 wr_clk = ~wr_clk;
    always #20 rd_clk = ~rd_clk;

    initial begin
        wr_clk = 0;
        rd_clk = 0;
        wr_en = 0;
        rd_en = 0;

        rd_rst = 0;
        wr_rst = 0;

        #25;
        rd_rst = 1;
        wr_rst = 1;

        #1000 $finish;
    end

    task write_ramdom_data;
        output wrote;
        begin
            @(negedge wr_clk);
            if(~full) begin
                wr_data = $random;
                wr_en = 1;
                wrote = 1;
            end
            else begin
                wr_en = 0;
                wrote = 0;
            end
        end
    endtask

    task read_data;
        output read;
        begin
            @(negedge rd_clk);
            if(~empty) begin
                rd_en = 1;
                read = 1;
            end
            else begin
                rd_en = 0;
                read = 0;
            end
        end
    endtask

    initial begin
        $dumpfile("test.vcd");
        $dumpvars(0,tb);
    end

    initial begin
        #27;

        while(writes < 20) begin
            write_ramdom_data(wrote);
            writes = writes + wrote;
        end

        @(posedge wr_clk) wr_en <= 0;
    end

    initial begin
        #27;

        while(reads < 20) begin
            read_data(read);
            reads = reads + read;
        end

        @(posedge rd_clk) rd_en <= 0;
    end

endmodule