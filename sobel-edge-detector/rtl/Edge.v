`timescale 1ns / 1ns

module Edge ( input clk, rst, input [7:0] R, G, B,
    output reg signed [7:0] output_x, output_y, output reg enable
);
    integer i;
    wire [7:0] Y; 
    wire [7:0] buff_reg[0:8];
    reg signed [10:0] sum_x, sum_y;
    reg [9:0] counter;
    reg [10:0] input_counter;
    assign Y = (R >> 2) + (R >> 5) + (G >> 1) + (G >> 4) + (B >> 3) - (B >> 6);

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            input_counter <= 11'b0;
        end
        else begin    //482+482+3 = 967
            if(input_counter < 11'd967) input_counter <= input_counter + 1;
            else input_counter <= input_counter;
        end
    end

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            counter <= 10'b0;
        end else begin
            if(input_counter >= 11'd967) begin   
                if(counter == 10'd481) begin
                    counter <= 10'b0;
                end else begin
                    counter <= counter + 1;
                end                
            end else begin
                counter <= 10'b0;
            end
        end
    end

    //pass invalid convolution by enable = 0
    always @(*) begin  
        // enable = (counter == 0 || counter == 481)? 1'b0 : 1'b1;
        if(input_counter < 11'd967)  begin
            enable <= 1'b0;
        end else begin
            enable <= (counter == 0 || counter == 481)? 1'b0 : 1'b1;
        end
    end

    LineBuffer #(.width(482)) L1(.clk(clk), .rst(rst), .data_in(buff_reg[3]), .data_out1(buff_reg[0]), .data_out2(buff_reg[1]), .data_out3(buff_reg[2]));
    LineBuffer #(.width(482)) L2(.clk(clk), .rst(rst), .data_in(buff_reg[6]), .data_out1(buff_reg[3]), .data_out2(buff_reg[4]), .data_out3(buff_reg[5]));
    LineBuffer #(.width(3)) L3(.clk(clk), .rst(rst), .data_in(Y), .data_out1(buff_reg[6]), .data_out2(buff_reg[7]), .data_out3(buff_reg[8]));
    
    // convolution
    always @(*) begin
        sum_x = (-1) * buff_reg[0] + buff_reg[2] - buff_reg[3] - buff_reg[3] + buff_reg[5] + buff_reg[5] - buff_reg[6] + buff_reg[8];
        sum_y = buff_reg[0] + buff_reg[1] + buff_reg[1] + buff_reg[2] - buff_reg[6] - buff_reg[7] - buff_reg[7] - buff_reg[8];
    end

    // output and compare with threshold = 100
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            output_x <= 8'b0;
            output_y <= 8'b0;
        end else begin
            if(sum_x >= 100) output_x <= 8'd255;
            else output_x <= 8'd0;
            if(sum_y >= 100) output_y <= 8'd255;
            else output_y <= 8'd0;
        end
    end
endmodule 

module LineBuffer ( input clk, rst, input [7:0] data_in,
    output [7:0] data_out1, data_out2, data_out3
);
    parameter width = 482;
    integer i;
    reg [7:0] shift_reg [0:width-1];
    assign data_out1 = shift_reg[0];
    assign data_out2 = shift_reg[1];
    assign data_out3 = shift_reg[2];

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            for(i=0 ; i < width; i = i + 1) begin  //innitial all shift_reg
                shift_reg[i] <= 8'b0000_0000;
            end
        end else begin
            for (i = 0; i< width-1; i=i+1) begin //shift left
                shift_reg[i] <= shift_reg[i+1];
            end
            shift_reg[width-1] <= data_in;
        end
    end
endmodule