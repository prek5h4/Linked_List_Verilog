module linked_list #(
    parameter N = 32, // maximum number of nodes in linked list
    parameter reset_count = 33'd500000000 // ~5 seconds for 100 MHz clk || for test bench kept 33'd50
)(
    input clk,
    input rst, // btnc button input
    input [2:0] op, // the state you want to go to
    input [7:0] data_in, // input data for switch 0-7
    output reg LED_over, // led for overflow when you add more than N nodes
    output reg LED_under, // led for underflow when you delete from empty list
    output [6:0] seg, // 7-segment display output
    output [3:0] an, // anode output
    output dp
);

    wire reset; // debounced reset signal
    debouncer db0(.clk(clk), .btn(rst), .clean(reset)); // initiating debouncer module

    // Defining what different op states mean
    localparam IDLE     = 3'b000; 
    localparam INSERT_H = 3'b100; 
    localparam INSERT_T = 3'b101; 
    localparam DELETE   = 3'b110; 
    localparam TRAVERSE = 3'b111; 

    // FSM states for DELETE
    localparam S_IDLE          = 3'd0;
    localparam S_DELETE_SEARCH = 3'd1;
    localparam S_DELETE_FOUND  = 3'd2;
    localparam S_DELETE_DONE   = 3'd3;

    reg [7:0] data_mem [0:N-1]; // data memory for linked list nodes(values of nodes)
    reg [5:0] next_ptr [0:N-1]; // next pointer memory for linked list nodes(next node index)
    reg [5:0] head, tail, free_ptr; // head, tail and free pointer indices
    reg [5:0] i, prev, curr; // iterator and pointers for delete operation
    reg [7:0] data_out; 

    reg [2:0] del_s; // state register for DELETE FSM
    reg del_a; // activate signal for DELETE FSM

    reg [2:0] prev_op; // to detect change in operation
    reg [29:0] timer;
    reg r = 0;

    reg tra_a;
    reg [5:0] tra_curr; 
    reg [28:0] tra_timer; 

    reg [6:0] seg0, seg1, seg2, seg3; // individual segment displays

    always @(posedge clk) begin
        if (reset) begin // reset all registers and memories
            for (i = 0; i < N-1; i = i + 1) // initialize free list
                next_ptr[i] <= i + 1;
            next_ptr[N-1] <= 6'd63; 
            free_ptr <= 0;
            head <= 6'd63;
            tail <= 6'd63;
            LED_over <= 0;
            LED_under <= 0;
            data_out <= 8'h00;
            del_s <= S_IDLE;
            del_a <= 0;
            prev <= 6'd63;
            curr <= 6'd63;
            r <= 1;
            timer <= 0;
            seg0 <= 7'b1111111;
            seg1 <= 7'b1111111;
            seg2 <= 7'b1111111;
            seg3 <= 7'b1111111;
            prev_op <= 3'b000;
            tra_curr <= 6'd63; 
            tra_a <= 0;
            tra_timer <= 0;
        end

        else if (r) begin // reset display after delay
            if (timer >= reset_count) begin
                r <= 0;
                timer <= 0;
                seg0 <= 7'b1111111; seg1 <= 7'b1111111;
                seg2 <= 7'b1111111; seg3 <= 7'b1111111;
            end else begin
                timer <= timer + 1;
                if (timer % 100000 == 0) begin
                    seg2 <= 7'b0101111; // r
                    seg1 <= 7'b0010010; // S
                    seg0 <= 7'b0000111; // t
                    seg3 <= 7'b0111111; // -
                end
            end
        end

        else begin
            if (op != prev_op) begin // on operation change
                del_a <= 0; // deactivate DELETE FSM
                del_s <= S_IDLE;
                tra_a <= 0;
                tra_timer <= 0;
                
                LED_over <= 0; LED_under <= 0;
                seg0 <= 7'b1111111; seg1 <= 7'b1111111;
                seg2 <= 7'b1111111; seg3 <= 7'b1111111;

                case (op)
                    IDLE: ;  // do nothing

                    INSERT_H: begin // insert at head
                        if (free_ptr == 6'd63) begin // overflow check
                            LED_over <= 1;
                        end else begin
                            i = free_ptr;
                            free_ptr = next_ptr[free_ptr];
                            data_mem[i] <= data_in;
                            next_ptr[i] <= head;
                            head <= i;
                            if (tail == 6'd63) // if list was empty
                                tail <= i;
                            seg0 <= hex2seg(data_in[3:0]);
                            seg1 <= hex2seg(data_in[7:4]);
                            seg2 <= 7'b0001000; seg3 <= 7'b0010010; 
                        end
                    end

                    INSERT_T: begin // insert at tail
                        if (free_ptr == 6'd63) begin // overflow check
                            LED_over <= 1; 
                        end else begin
                            i = free_ptr;
                            free_ptr = next_ptr[free_ptr];
                            data_mem[i] <= data_in;
                            next_ptr[i] <= 6'd63; 
                            if (head == 6'd63) begin // if list was empty
                                head <= i;
                                tail <= i;
                            end else begin
                                next_ptr[tail] <= i;
                                tail <= i;
                            end
                            seg0 <= hex2seg(data_in[3:0]);
                            seg1 <= hex2seg(data_in[7:4]);
                            seg2 <= 7'b0000111; seg3 <= 7'b0010010; 
                        end
                    end

                    DELETE: begin 
                        if (head == 6'd63) begin // underflow check
                            LED_under <= 1; 
                        end else begin
                            del_a <= 1;
                            del_s <= S_DELETE_SEARCH;
                            curr <= head;
                            prev <= 6'd63;
                        end
                    end

                    TRAVERSE: begin
                        if (head == 6'd63) begin // empty list 
                            data_out <= 8'h00;
                        end else begin
                            tra_a <= 1;
                            tra_timer <= 0;
                            tra_curr <= head; 
                            data_out <= data_mem[head];
                            seg0 <= hex2seg(data_mem[head][3:0]);
                            seg1 <= hex2seg(data_mem[head][7:4]);
                        end
                    end
                endcase
                prev_op <= op; 
            end
            
            // FSM for DELETE
            if (del_a) begin
                case (del_s)
                    S_DELETE_SEARCH: begin
                        if (curr == 6'd63) begin
                            del_a <= 0;
                            del_s <= S_IDLE;
                            seg2 <= 7'b0001110; 
                            seg3 <= 7'b1111111;
                        end else if (data_mem[curr] == data_in) begin
                            del_s <= S_DELETE_FOUND;
                        end else begin
                            prev <= curr;
                            curr <= next_ptr[curr];
                        end
                    end

                    S_DELETE_FOUND: begin
                        if (prev == 6'd63) begin
                            head <= next_ptr[curr]; 
                        end else begin
                            next_ptr[prev] <= next_ptr[curr]; 
                        end
                        
                        if (curr == tail) begin
                            tail <= prev;
                        end
                        
                        next_ptr[curr] <= free_ptr;
                        free_ptr <= curr;
                        
                        del_s <= S_DELETE_DONE;
                    end

                    S_DELETE_DONE: begin
                        del_a <= 0;
                        del_s <= S_IDLE;
                        seg2 <= 7'b0001000; 
                        seg3 <= 7'b1111111;
                    end
                endcase
            end
            
            // TRAVERSE logic
            if (tra_a) begin
                if (tra_curr == 6'd63) begin
                    tra_a <= 0;
                    tra_timer <= 0;
                    data_out <= 8'h00;
                    seg0 <= 7'b1111111; seg1 <= 7'b1111111;
                end else if (tra_timer >= 29'd300_000_000) begin
                    tra_timer <= 0;
                    tra_curr <= next_ptr[tra_curr]; 
                    if (tra_curr != 6'd63) begin
                        data_out <= data_mem[tra_curr];
                        seg0 <= hex2seg(data_mem[tra_curr][3:0]);
                        seg1 <= hex2seg(data_mem[tra_curr][7:4]);
                    end
                end else begin
                    tra_timer <= tra_timer + 1;
                end
            end
        end
    end

    // initialize anode_choice
    anode_choice anode( 
        .clk(clk),
        .seg0(seg0),
        .seg1(seg1),
        .seg2(seg2),
        .seg3(seg3),
        .seg(seg),
        .an(an)
    );

    assign dp = 1'b1;

    function [6:0] hex2seg(input [3:0] val);
        case (val)
            4'h0: hex2seg = 7'b1000000;
            4'h1: hex2seg = 7'b1111001;
            4'h2: hex2seg = 7'b0100100;
            4'h3: hex2seg = 7'b0110000;
            4'h4: hex2seg = 7'b0011001;
            4'h5: hex2seg = 7'b0010010;
            4'h6: hex2seg = 7'b0000010;
            4'h7: hex2seg = 7'b1111000;
            4'h8: hex2seg = 7'b0000000;
            4'h9: hex2seg = 7'b0010000;
            4'hA: hex2seg = 7'b0001000;
            4'hB: hex2seg = 7'b0000011;
            4'hC: hex2seg = 7'b1000110;
            4'hD: hex2seg = 7'b0100001;
            4'hE: hex2seg = 7'b0000110;
            4'hF: hex2seg = 7'b0001110;
        endcase
    endfunction
endmodule

module debouncer(
    input clk,
    input btn,
    output reg clean
);
    
    reg [19:0] count;
    reg noise;

    always @(posedge clk) begin
        noise <= btn;
        if (noise == clean)
            count <= 0;
        else begin
            count <= count + 1;
            if (count == 20'hFFFFF) begin
                clean <= noise;
                count <= 0;
            end
        end
    end
endmodule

module anode_choice(
    input clk,
    input [6:0] seg0,
    input [6:0] seg1,
    input [6:0] seg2,
    input [6:0] seg3,
    output reg [6:0] seg,
    output reg [3:0] an
);

    reg [1:0] sel;
    reg [16:0] cnt;

    always @(posedge clk) begin
        cnt <= cnt + 1;
        sel <= cnt[16:15];
    end

    always @(*) begin
        case (sel)
            2'b00: begin seg = seg0; an = 4'b1110; end
            2'b01: begin seg = seg1; an = 4'b1101; end
            2'b10: begin seg = seg2; an = 4'b1011; end
            2'b11: begin seg = seg3; an = 4'b0111; end
        endcase
    end

endmodule