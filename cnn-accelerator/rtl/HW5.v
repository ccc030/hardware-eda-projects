`timescale 1ps / 1ps
`define padding_size    (224+2) * (224+2)
`define buffer_size  	226*2+3
`define img_size    	224*224




//////////////////////////////////////////   LineBuffer  ////////////////////////////////////////


module LineBuffer (
    input clk, rst,
    input signed [8:0] data_in,
    output signed  [8:0] data_out1, data_out2, data_out3
);
    parameter width = 226;    // 224 + padding 
    integer i;
    reg signed [8:0] shift_reg [0:width-1];
    assign data_out1 = shift_reg[0];
    assign data_out2 = shift_reg[1];
    assign data_out3 = shift_reg[2];

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            for(i=0 ; i < width; i = i + 1) begin
                shift_reg[i] <= 9'b0_0000_0000;
            end
        end else begin
            for (i = 0; i< width-1; i=i+1) begin
                shift_reg[i] <= shift_reg[i+1];
            end
            shift_reg[width-1] <= data_in;
        end
    end
endmodule


//////////////////////////////////  HW5  ////////////////////////////////////////////////

module HW5 (
    input clk, rst, layer_sel, last_channel,
    input signed [8:0] input_CH1, input_CH2, input_CH3, input_CH4, 
    input signed [15:0] weight1_1, weight1_2, weight1_3, weight1_4,  //first  kernel 
    input signed [15:0] weight2_1, weight2_2, weight2_3, weight2_4,  //second kernel 
    input signed [15:0] weight3_1, weight3_2, weight3_3, weight3_4,  //third  kernel 
    input signed [15:0] weight4_1, weight4_2, weight4_3, weight4_4,  //fourth kernel
    input signed [15:0] bias1, bias2, bias3, bias4,     
    input signed [35:0] partial_in1, partial_in2, partial_in3, partial_in4,
    output reg enable,
    output signed [35:0] temp_sum1, temp_sum2, temp_sum3, temp_sum4,
    output [7:0] bmp_1, bmp_2, bmp_3, bmp_4
);
    //---------------------------------------image buffer -------------------------------------------------------------
    wire signed [8:0] buff_out_1[0:9];
    wire signed [8:0] buff_out_2[0:9];
    wire signed [8:0] buff_out_3[0:9];
    wire signed [8:0] buff_out_4[0:9];
    //channel 1
    LineBuffer#(.width(226)) CH1_1(.clk(clk), .rst(rst), .data_in(buff_out_1[3]), .data_out1(buff_out_1[0]), .data_out2(buff_out_1[1]), .data_out3(buff_out_1[2]));
    LineBuffer#(.width(226)) CH1_2(.clk(clk), .rst(rst), .data_in(buff_out_1[6]), .data_out1(buff_out_1[3]), .data_out2(buff_out_1[4]), .data_out3(buff_out_1[5]));
    LineBuffer#(.width(3))   CH1_3(.clk(clk), .rst(rst), .data_in(input_CH1),    .data_out1(buff_out_1[6]), .data_out2(buff_out_1[7]), .data_out3(buff_out_1[8]));
    //channel 2 
    LineBuffer#(.width(226)) CH2_1(.clk(clk), .rst(rst), .data_in(buff_out_2[3]), .data_out1(buff_out_2[0]), .data_out2(buff_out_2[1]), .data_out3(buff_out_2[2]));
    LineBuffer#(.width(226)) CH2_2(.clk(clk), .rst(rst), .data_in(buff_out_2[6]), .data_out1(buff_out_2[3]), .data_out2(buff_out_2[4]), .data_out3(buff_out_2[5]));
    LineBuffer#(.width(3))   CH2_3(.clk(clk), .rst(rst), .data_in(input_CH2),    .data_out1(buff_out_2[6]), .data_out2(buff_out_2[7]), .data_out3(buff_out_2[8]));
    //channel 3 
    LineBuffer#(.width(226)) CH3_1(.clk(clk), .rst(rst), .data_in(buff_out_3[3]), .data_out1(buff_out_3[0]), .data_out2(buff_out_3[1]), .data_out3(buff_out_3[2]));
    LineBuffer#(.width(226)) CH3_2(.clk(clk), .rst(rst), .data_in(buff_out_3[6]), .data_out1(buff_out_3[3]), .data_out2(buff_out_3[4]), .data_out3(buff_out_3[5]));
    LineBuffer#(.width(3))   CH3_3(.clk(clk), .rst(rst), .data_in(input_CH3),    .data_out1(buff_out_3[6]), .data_out2(buff_out_3[7]), .data_out3(buff_out_3[8]));
    //channel 4 
    LineBuffer#(.width(226)) CH4_1(.clk(clk), .rst(rst), .data_in(buff_out_4[3]), .data_out1(buff_out_4[0]), .data_out2(buff_out_4[1]), .data_out3(buff_out_4[2]));
    LineBuffer#(.width(226)) CH4_2(.clk(clk), .rst(rst), .data_in(buff_out_4[6]), .data_out1(buff_out_4[3]), .data_out2(buff_out_4[4]), .data_out3(buff_out_4[5]));
    LineBuffer#(.width(3))   CH4_3(.clk(clk), .rst(rst), .data_in(input_CH4),    .data_out1(buff_out_4[6]), .data_out2(buff_out_4[7]), .data_out3(buff_out_4[8]));
    
    //--------------------------------------------------------------------------------------------------------------------------------------------------------------

    integer i;
    reg [8:0] input_counter;
    reg [8:0] counter;
     

    always @(*) begin
        // enable = (counter == 0 || counter == 481)? 1'b0 : 1'b1;
        if(input_counter < 9'd454)  begin
            enable <= 1'b0;
        end else begin
            enable <= (counter == 0 || counter == 225)? 1'b0 : 1'b1;
        end
    end

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            input_counter <= 9'b0;
        end
        else begin
            if(input_counter < 9'd455) input_counter <= input_counter + 1;
            else input_counter <= input_counter;
        end
    end

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            counter <= 9'b0;
        end else begin
            if(input_counter >= 9'd454) begin
                if(counter == 9'd225) begin
                    counter <= 9'b0;
                end else begin
                    counter <= counter + 1;
                end                
            end else begin
                counter <= 9'b0;
            end
        end
    end
    
    //--------------------------------------------kernel --------------------------
    //weight for PE , 1 kernel -> 9 weights
    reg signed [15:0] kernel1_1[0:8], kernel1_2[0:8], kernel1_3[0:8], kernel1_4[0:8];
    reg signed [15:0] kernel2_1[0:8], kernel2_2[0:8], kernel2_3[0:8], kernel2_4[0:8];
    reg signed [15:0] kernel3_1[0:8], kernel3_2[0:8], kernel3_3[0:8], kernel3_4[0:8];
    reg signed [15:0] kernel4_1[0:8], kernel4_2[0:8], kernel4_3[0:8], kernel4_4[0:8];
    //kernel count 0~8
    reg [4:0] kernel_idx;
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            kernel_idx <= 5'd0;
            for(i = 0 ; i < 9 ; i = i + 1) begin
                kernel1_1[i] <= 16'b0;
                kernel1_2[i] <= 16'b0;
                kernel1_3[i] <= 16'b0;
                kernel1_4[i] <= 16'b0;
                kernel2_1[i] <= 16'b0;
                kernel2_2[i] <= 16'b0;
                kernel2_3[i] <= 16'b0;
                kernel2_4[i] <= 16'b0;
                kernel3_1[i] <= 16'b0;
                kernel3_2[i] <= 16'b0;
                kernel3_3[i] <= 16'b0;
                kernel3_4[i] <= 16'b0;
                kernel4_1[i] <= 16'b0;
                kernel4_2[i] <= 16'b0;
                kernel4_3[i] <= 16'b0;
                kernel4_4[i] <= 16'b0;
            end
        end
        else begin
            if(kernel_idx < 9) begin
                kernel_idx <= kernel_idx + 1;
                kernel1_1[kernel_idx] <= weight1_1;
                kernel1_2[kernel_idx] <= weight1_2;
                kernel1_3[kernel_idx] <= weight1_3;
                kernel1_4[kernel_idx] <= weight1_4;
                kernel2_1[kernel_idx] <= weight2_1;
                kernel2_2[kernel_idx] <= weight2_2;
                kernel2_3[kernel_idx] <= weight2_3;
                kernel2_4[kernel_idx] <= weight2_4;
                kernel3_1[kernel_idx] <= weight3_1;
                kernel3_2[kernel_idx] <= weight3_2;
                kernel3_3[kernel_idx] <= weight3_3;
                kernel3_4[kernel_idx] <= weight3_4;
                kernel4_1[kernel_idx] <= weight4_1;
                kernel4_2[kernel_idx] <= weight4_2;
                kernel4_3[kernel_idx] <= weight4_3;
                kernel4_4[kernel_idx] <= weight4_4;
            end
        end
    end

    
    
    
    
    //-----------------------------------------------------------------convolution-----------------------------------------------
    wire signed [35:0] sum_convolution1_1, sum_convolution1_2, sum_convolution1_3, sum_convolution1_4;
    wire signed [35:0] sum_convolution2_1, sum_convolution2_2, sum_convolution2_3, sum_convolution2_4;
    wire signed [35:0] sum_convolution3_1, sum_convolution3_2, sum_convolution3_3, sum_convolution3_4;
    wire signed [35:0] sum_convolution4_1, sum_convolution4_2, sum_convolution4_3, sum_convolution4_4;
   
   
    ////////////////  first PE 
    assign sum_convolution1_1  =  (buff_out_1[0] * kernel1_1[0] + buff_out_1[1] * kernel1_1[1]) + (buff_out_1[2] * kernel1_1[2] + buff_out_1[3] * kernel1_1[3]) + 
                           (buff_out_1[4] * kernel1_1[4] + buff_out_1[5] * kernel1_1[5]) + (buff_out_1[6] * kernel1_1[6] + buff_out_1[7] * kernel1_1[7]) + 
                           (buff_out_1[8] * kernel1_1[8]);

    assign sum_convolution1_2  =  (buff_out_2[0] * kernel1_2[0] + buff_out_2[1] * kernel1_2[1]) + (buff_out_2[2] * kernel1_2[2] + buff_out_2[3] * kernel1_2[3]) + 
                           (buff_out_2[4] * kernel1_2[4] + buff_out_2[5] * kernel1_2[5]) + (buff_out_2[6] * kernel1_2[6] + buff_out_2[7] * kernel1_2[7]) + 
                           (buff_out_2[8] * kernel1_2[8]);

    assign sum_convolution1_3  =  (buff_out_3[0] * kernel1_3[0] + buff_out_3[1] * kernel1_3[1]) + (buff_out_3[2] * kernel1_3[2] + buff_out_3[3] * kernel1_3[3]) + 
                           (buff_out_3[4] * kernel1_3[4] + buff_out_3[5] * kernel1_3[5]) + (buff_out_3[6] * kernel1_3[6] + buff_out_3[7] * kernel1_3[7]) + 
                           (buff_out_3[8] * kernel1_3[8]);

    assign sum_convolution1_4  =  (buff_out_4[0] * kernel1_4[0] + buff_out_4[1] * kernel1_4[1]) + (buff_out_4[2] * kernel1_4[2] + buff_out_4[3] * kernel1_4[3]) + 
                           (buff_out_4[4] * kernel1_4[4] + buff_out_4[5] * kernel1_4[5]) + (buff_out_4[6] * kernel1_4[6] + buff_out_4[7] * kernel1_4[7]) + 
                           (buff_out_4[8] * kernel1_4[8]);
    
    
    ///////////////// second PE 
    assign sum_convolution2_1  =  (buff_out_1[0] * kernel2_1[0] + buff_out_1[1] * kernel2_1[1]) + (buff_out_1[2] * kernel2_1[2] + buff_out_1[3] * kernel2_1[3]) + 
                           (buff_out_1[4] * kernel2_1[4] + buff_out_1[5] * kernel2_1[5]) + (buff_out_1[6] * kernel2_1[6] + buff_out_1[7] * kernel2_1[7]) + 
                           (buff_out_1[8] * kernel2_1[8]);

    assign sum_convolution2_2  =  (buff_out_2[0] * kernel2_2[0] + buff_out_2[1] * kernel2_2[1]) + (buff_out_2[2] * kernel2_2[2] + buff_out_2[3] * kernel2_2[3]) + 
                           (buff_out_2[4] * kernel2_2[4] + buff_out_2[5] * kernel2_2[5]) + (buff_out_2[6] * kernel2_2[6] + buff_out_2[7] * kernel2_2[7]) + 
                           (buff_out_2[8] * kernel2_2[8]);

    assign sum_convolution2_3  =  (buff_out_3[0] * kernel2_3[0] + buff_out_3[1] * kernel2_3[1]) + (buff_out_3[2] * kernel2_3[2] + buff_out_3[3] * kernel2_3[3]) + 
                           (buff_out_3[4] * kernel2_3[4] + buff_out_3[5] * kernel2_3[5]) + (buff_out_3[6] * kernel2_3[6] + buff_out_3[7] * kernel2_3[7]) + 
                           (buff_out_3[8] * kernel2_3[8]);

    assign sum_convolution2_4  =  (buff_out_4[0] * kernel2_4[0] + buff_out_4[1] * kernel2_4[1]) + (buff_out_4[2] * kernel2_4[2] + buff_out_4[3] * kernel2_4[3]) + 
                           (buff_out_4[4] * kernel2_4[4] + buff_out_4[5] * kernel2_4[5]) + (buff_out_4[6] * kernel2_4[6] + buff_out_4[7] * kernel2_4[7]) + 
                           (buff_out_4[8] * kernel2_4[8]);
    
    
    //////////////////// third PE 
    assign sum_convolution3_1  =  (buff_out_1[0] * kernel3_1[0] + buff_out_1[1] * kernel3_1[1]) + (buff_out_1[2] * kernel3_1[2] + buff_out_1[3] * kernel3_1[3]) + 
                           (buff_out_1[4] * kernel3_1[4] + buff_out_1[5] * kernel3_1[5]) + (buff_out_1[6] * kernel3_1[6] + buff_out_1[7] * kernel3_1[7]) + 
                           (buff_out_1[8] * kernel3_1[8]);

    assign sum_convolution3_2  =  (buff_out_2[0] * kernel3_2[0] + buff_out_2[1] * kernel3_2[1]) + (buff_out_2[2] * kernel3_2[2] + buff_out_2[3] * kernel3_2[3]) + 
                           (buff_out_2[4] * kernel3_2[4] + buff_out_2[5] * kernel3_2[5]) + (buff_out_2[6] * kernel3_2[6] + buff_out_2[7] * kernel3_2[7]) + 
                           (buff_out_2[8] * kernel3_2[8]);

    assign sum_convolution3_3  =  (buff_out_3[0] * kernel3_3[0] + buff_out_3[1] * kernel3_3[1]) + (buff_out_3[2] * kernel3_3[2] + buff_out_3[3] * kernel3_3[3]) + 
                           (buff_out_3[4] * kernel3_3[4] + buff_out_3[5] * kernel3_3[5]) + (buff_out_3[6] * kernel3_3[6] + buff_out_3[7] * kernel3_3[7]) + 
                           (buff_out_3[8] * kernel3_3[8]);

    assign sum_convolution3_4  =  (buff_out_4[0] * kernel3_4[0] + buff_out_4[1] * kernel3_4[1]) + (buff_out_4[2] * kernel3_4[2] + buff_out_4[3] * kernel3_4[3]) + 
                           (buff_out_4[4] * kernel3_4[4] + buff_out_4[5] * kernel3_4[5]) + (buff_out_4[6] * kernel3_4[6] + buff_out_4[7] * kernel3_4[7]) + 
                           (buff_out_4[8] * kernel3_4[8]);
    
    
    /////////////////////  fourth PE 
    assign sum_convolution4_1  =  (buff_out_1[0] * kernel4_1[0] + buff_out_1[1] * kernel4_1[1]) + (buff_out_1[2] * kernel4_1[2] + buff_out_1[3] * kernel4_1[3]) + 
                           (buff_out_1[4] * kernel4_1[4] + buff_out_1[5] * kernel4_1[5]) + (buff_out_1[6] * kernel4_1[6] + buff_out_1[7] * kernel4_1[7]) + 
                           (buff_out_1[8] * kernel4_1[8]);

    assign sum_convolution4_2  =  (buff_out_2[0] * kernel4_2[0] + buff_out_2[1] * kernel4_2[1]) + (buff_out_2[2] * kernel4_2[2] + buff_out_2[3] * kernel4_2[3]) + 
                           (buff_out_2[4] * kernel4_2[4] + buff_out_2[5] * kernel4_2[5]) + (buff_out_2[6] * kernel4_2[6] + buff_out_2[7] * kernel4_2[7]) + 
                           (buff_out_2[8] * kernel4_2[8]);

    assign sum_convolution4_3  =  (buff_out_3[0] * kernel4_3[0] + buff_out_3[1] * kernel4_3[1]) + (buff_out_3[2] * kernel4_3[2] + buff_out_3[3] * kernel4_3[3]) + 
                           (buff_out_3[4] * kernel4_3[4] + buff_out_3[5] * kernel4_3[5]) + (buff_out_3[6] * kernel4_3[6] + buff_out_3[7] * kernel4_3[7]) + 
                           (buff_out_3[8] * kernel4_3[8]);

    assign sum_convolution4_4  =  (buff_out_4[0] * kernel4_4[0] + buff_out_4[1] * kernel4_4[1]) + (buff_out_4[2] * kernel4_4[2] + buff_out_4[3] * kernel4_4[3]) + 
                           (buff_out_4[4] * kernel4_4[4] + buff_out_4[5] * kernel4_4[5]) + (buff_out_4[6] * kernel4_4[6] + buff_out_4[7] * kernel4_4[7]) + 
                           (buff_out_4[8] * kernel4_4[8]);



    //-----------------------------------------------sum & RELU -----------------------------------------------------------
    wire signed [35:0] relu_sum1, relu_sum2, relu_sum3, relu_sum4;
    wire signed [35:0] temp_bias1, temp_bias2, temp_bias3, temp_bias4;
    wire signed [35:0] temp_result1, temp_result2, temp_result3, temp_result4;

    assign temp_sum1 =  (sum_convolution1_1 + sum_convolution1_2) + (sum_convolution1_3 + sum_convolution1_4);
    assign temp_sum2 =  (sum_convolution2_1 + sum_convolution2_2) + (sum_convolution2_3 + sum_convolution2_4);
    assign temp_sum3 =  (sum_convolution3_1 + sum_convolution3_2) + (sum_convolution3_3 + sum_convolution3_4);
    assign temp_sum4 =  (sum_convolution4_1 + sum_convolution4_2) + (sum_convolution4_3 + sum_convolution4_4);

    assign relu_sum1 = (partial_in1 + bias1) < 0 ? 0 : partial_in1 + bias1;
    assign relu_sum2 = (partial_in2 + bias2) < 0 ? 0 : partial_in2 + bias2;
    assign relu_sum3 = (partial_in3 + bias3) < 0 ? 0 : partial_in3 + bias3;
    assign relu_sum4 = (partial_in4 + bias4) < 0 ? 0 : partial_in4 + bias4;

    assign bmp_1 = layer_sel ? relu_sum1[14:7] : relu_sum1[11:4];
    assign bmp_2 = layer_sel ? relu_sum2[14:7] : relu_sum2[11:4];
    assign bmp_3 = layer_sel ? relu_sum3[14:7] : relu_sum3[11:4];
    assign bmp_4 = layer_sel ? relu_sum4[14:7] : relu_sum4[11:4];


    //-----------------------------------------------------------------------------------------------------------------
endmodule
    

