`timescale 1ns / 1ps

module linked_list_tb;
    parameter N = 2;
    parameter CLK_PERIOD = 10;
    
    reg clk;
    reg rst;
    reg [2:0] op;
    reg [7:0] data_in;
    wire LED_over;
    wire LED_under;
    wire [6:0] seg;
    wire [3:0] an;
    wire dp;
    
    linked_list #(
        .N(N),
        .reset_count(33'd200)
    ) uut (
        .clk(clk),
        .rst(rst),
        .op(op),
        .data_in(data_in),
        .LED_over(LED_over),
        .LED_under(LED_under),
        .seg(seg),
        .an(an),
        .dp(dp)
    );
    
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end
    
    initial begin
        $dumpfile("linked_list_tb.vcd");
        $dumpvars(0, linked_list_tb);
    end
    
    initial begin
        op = 3'b000;
        data_in = 8'h00;
        rst = 0;
        #100;
        
        rst = 1;
        #1500;
        rst = 0;
        #3000;
        
        op = 3'b100;
        data_in = 8'h0A;
        #50;
        op = 3'b000;
        #200;
        
        op = 3'b100;
        data_in = 8'h14;
        #50;
        op = 3'b000;
        #200;
        
        op = 3'b100;
        data_in = 8'h32;
        #50;
        op = 3'b000;
        #200;
        
        op = 3'b111;
        #50;
        op = 3'b000;
        #300;
        
        op = 3'b110;
        data_in = 8'h14;
        #50;
        op = 3'b000;
        #300;
        
        op = 3'b111;
        #50;
        op = 3'b000;
        #300;
        
        op = 3'b110;
        data_in = 8'h0A;
        #50;
        op = 3'b000;
        #300;
        
        op = 3'b111;
        #50;
        op = 3'b000;
        #300;
        
        #200;
        $finish;
    end
endmodule