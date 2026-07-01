/*
=============================================
        CORDIC Verification Report
=============================================

Total Test Vectors            : 100000
Vectors Used                  : 99989
Magnitude Threshold           : |V| > 0.010

Maximum Angle Error (deg)     : 0.303253
Mean Angle Error (deg)        : 0.005495
RMSE Angle Error (deg)        : 0.007893

Maximum Magnitude Error (%)   : 1.397211
Mean Magnitude Error (%)      : 0.007896
RMSE Magnitude Error (%)      : 0.021332

Worst Angle Vector
x = 0.003632
y = 0.013184
|V| = 0.013675

Worst Magnitude Vector
x = -0.006165
y = -0.010620
|V| = 0.012280

=============================================
*/
module cordic(
    input clk,
    input start,
    input signed [15:0] x_in,
    input signed [15:0] y_in,
    output reg signed [16:0] magnitude,
    output reg signed [16:0] angle,
    output reg busy,
    output reg done);
    reg signed [15:0] atan_table [0:15];
      initial begin
        atan_table[0]  = 16'sd11520; // 45.0000
        atan_table[1]  = 16'sd6801;  // 26.5651
        atan_table[2]  = 16'sd3593;  // 14.0362
        atan_table[3]  = 16'sd1824;  // 7.1250
        atan_table[4]  = 16'sd916;   // 3.5763
        atan_table[5]  = 16'sd458;   // 1.7899
        atan_table[6]  = 16'sd229;   // 0.8952
        atan_table[7]  = 16'sd115;   // 0.4476
        atan_table[8]  = 16'sd57;    // 0.2238
        atan_table[9]  = 16'sd29;    // 0.1119
        atan_table[10] = 16'sd14;    // 0.0560
        atan_table[11] = 16'sd7;     // 0.0280
        atan_table[12] = 16'sd4;     // 0.0140
        atan_table[13] = 16'sd2;     // 0.0070
        atan_table[14] = 16'sd1;     // 0.0035
        atan_table[15] = 16'sd1;     // 0.0017
    end
reg signed [19:0] x=0;
reg signed [19:0] y=0;
reg signed [15:0] z=0;
reg [4:0] state=0;
always @(posedge clk) begin
    if(start && state==0) begin
        x<=0;
        y<=0;
        z<=0;
        state<=5'd1;
        done<=0;
        busy<=1;
    end
    else 
    case(state) 
    5'd1: begin
        if(y_in>=0) begin
        x<=x_in+y_in;
        y<=y_in-x_in;
        z<=z+atan_table[state-1];
        end
        else begin
        x<=x_in-y_in;
        y<=y_in+x_in;
        z<=z-atan_table[state-1];
    end       
        state<=state+1;
    end
    5'd2,
    5'd3,
    5'd4,
    5'd5,
    5'd6,
    5'd7,
    5'd8,
    5'd9,
    5'd10,
    5'd11,
    5'd12,
    5'd13,
    5'd14,
    5'd15,
    5'd16:
    begin
        if(y>=0) begin
        x<=x+(y>>>(state-1));
        y<=y-(x>>>(state-1));
        z<=z+atan_table[(state-1)];
        end
        else begin
        x<=x-(y>>>(state-1));
        y<=y+(x>>>(state-1));
        z<=z-atan_table[(state-1)];
        end
        state<=state+1;
    end
    5'd17: begin
    magnitude <= (x * 40'sd19898) >>> 15;
    angle <= z;
    done <= 1;
    busy <= 0;
    state <= 5'd18;
    end
    5'd18: begin
    done <= 0;
    state <= 5'd0;
    end
    
endcase
end
endmodule