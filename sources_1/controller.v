// `include "clock_divider.v"
// `include "display.v"
// `include "input_listener.v"
// `include "traffic_light.v"

module controller (
    input clk,          // 100MHz Clock
    input btnC,         // reset button
    input btnR,         // walk button
    input sw,           // traffic sensor
    output [3:0] an,    // 4 Anodes
    output [6:0] seg,   // 7 Cathodes
    output dp
);

    // input control signals
    wire reset = btnC;  // reset is safe when bouncy so all good
    wire traffic_sensor = sw;
    wire walk_button;
    
    // Timing pulses
    wire pulse_1hz;
    wire pulse_1Khz;
    
    // signal values
    wire main_red;
    wire main_yellow;
    wire main_green;

    wire side_red;
    wire side_yellow;
    wire side_green;
    
    wire walk_reg;
    wire [4:0] timer;

    input_listener walk_listener (
        .clk(clk),
        .reset(reset),
        .valid_time(pulse_1Khz),
        .btn_in(btnR),
        .output_event(walk_button)
    );

    clock_divider u_clk_div (
        .clk(clk),
        .pulse_1Khz(pulse_1Khz),
        .pulse_1hz(pulse_1hz)
    );

    traffic_light u_traffic_light (
        .clk(clk),
        .rst(reset),
        .clk_en(pulse_1hz),

        .walk_button(walk_button),
        .traffic_sensor(traffic_sensor),

        .main_red(main_red),
        .main_yellow(main_yellow),
        .main_green(main_green),
        .side_red(side_red),
        .side_yellow(side_yellow),
        .side_green(side_green),
        .walk_reg(walk_reg),

        .timer(timer)
    );

    display u_display (
        .clk(pulse_1Khz),

        .main_red(main_red),
        .main_yellow(main_yellow),
        .main_green(main_green),
        .side_red(side_red),
        .side_yellow(side_yellow),
        .side_green(side_green),
        .walk_reg(walk_reg),

        .timer(timer),

        .anode(an),
        .seg(seg),
        .dp(dp)
    );
    
endmodule
