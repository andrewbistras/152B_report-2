
module clock_divider(
    input  clk,
    output reg pulse_1Khz,
    output reg pulse_1hz
);
    reg [16:0] counter_1k;      // For 1kHz (100MHz / 100000)
    reg [9:0] counter_1;       // For 1Hz from 1kHz
    
    // 1kHz
    always @(posedge clk) begin
        if (counter_1k == 17'd99999) begin
            counter_1k <= 1'b0;
            pulse_1Khz <= 1'b1;
        end else begin
            counter_1k <= counter_1k + 1;
            pulse_1Khz <= 1'b0;
        end
    end
    
    // 1Hz from 1kHz (divide by 1000)
    always @(posedge clk) begin
        if (pulse_1Khz) begin
            if (counter_1 == 10'd999) begin
                counter_1 <= 1'b0;
                pulse_1hz <= 1'b1;
            end else begin
                counter_1 <= counter_1 + 1;
                pulse_1hz <= 1'b0;
            end
        end else begin
            pulse_1hz <= 1'b0;
        end
    end
    
endmodule
