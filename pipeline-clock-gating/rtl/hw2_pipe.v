module hw2_pipe (input signed [7:0] a, b, c, input s, rst, clk, output signed [15:0] d);
    wire signed [8:0] sum;
    wire signed [7:0] c_2;

    pipe1 u1 (.a(a), .b(b), .c(c), .s(s), .clk(clk), .rst(rst), .r_sum(sum), .r_c(c_2));
    pipe2 u2 (.sum(sum), .c(c_2), .clk(clk), .rst(rst), .r_d(d));

endmodule

module pipe1 (
    input  signed [7:0] a, b, c,
    input  clk, s, rst,
    output reg signed [8:0] r_sum,
    output reg signed [7:0] r_c
);
    wire signed [8:0] comb_sum;
    assign comb_sum = s ? (a + b) : (a - b);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            r_sum <= 9'sd0;
            r_c   <= 8'sd0;
        end else begin
            r_sum <= comb_sum;
            r_c   <= c;
        end
    end
endmodule


module pipe2 (
    input signed [8:0] sum,
    input signed [7:0] c,
    input clk, rst,
    output reg signed [15:0] r_d
);
    wire signed [15:0] comb_mult;
    assign comb_mult = sum * c;

    always @(posedge clk or posedge rst) begin
        if (rst)
            r_d <= 16'sd0;
        else
            r_d <= comb_mult;
    end
endmodule
