`timescale 1ns/1ps

module tb_cordic;

    reg clk;
    reg start;
    reg signed [15:0] x_in,x0;
    reg signed [15:0] y_in,y0;
    wire signed [16:0] magnitude;
    wire signed [16:0] angle;
    wire busy;
    wire done;
    reg signed [16:0] offset;

    cordic dut (
        .clk(clk),
        .start(start),
        .x_in(x0),
        .y_in(y0),
        .magnitude(magnitude),
        .angle(angle),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        clk   = 0;
        start = 0;
        x_in  = $rtoi(-0.8*32768);
        y_in  = $rtoi(0.6*32768);

        if(x_in<0) begin
            x0=-x_in;
            y0=-y_in;
            offset = (y_in >= 0) ? 17'sd46080 : -17'sd46080;
        end
        else begin
            x0=x_in;
            y0=y_in;
            offset=0;
        end

        #12;
        start = 1;
        #10;
        start = 0;
    end

    initial begin
        #1;
        $display("x=%d y=%d z=%d", dut.x, dut.y, dut.z);
    end

    initial begin
        $display("Starting simulation...");
        wait(done);
        #1;
        $display("------------------------");
        $display("Raw magnitude = %d", magnitude);
        $display("Raw angle     = %d", angle);

        $display("Magnitude(Q1.15) ≈ %f",
                 $itor(magnitude)/32768.0);

        $display("Angle(Q8.8) ≈ %f degrees",
                 $itor(angle+offset)/256.0);

        $display("------------------------");
        $finish;
    end

endmodule