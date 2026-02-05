`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/30/2026 01:36:27 PM
// Design Name: 
// Module Name: traffic_light_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module traffic_light_tb;

    // Inputs
    reg clk;
    reg rst;
    reg walk_button;
    reg traffic_sensor;

    // Outputs
    wire main_red, main_yellow, main_green;
    wire side_red, side_yellow, side_green;
    wire walk_light;

    // DUT
    traffic_light dut (
        .clk(clk),
        .rst(rst),
        .walk_button(walk_button),
        .traffic_sensor(traffic_sensor),
        .main_red(main_red),
        .main_yellow(main_yellow),
        .main_green(main_green),
        .side_red(side_red),
        .side_yellow(side_yellow),
        .side_green(side_green),
        .walk_light(walk_light)
    );

    // ============================
    // Clock generation (system clk)
    // ============================
    // 10ns period ? fast simulation
    always #5 clk = ~clk;

    // Utility: wait N clock cycles
    task wait_cycles(input integer n);
        integer i;
        begin
            for (i = 0; i < n; i = i + 1)
                @(posedge clk);
        end
    endtask

    initial begin
        // Init
        clk = 0;
        rst = 0;
        walk_button = 0;
        traffic_sensor = 0;

        // ============================
        // RESET
        // ============================
        $display("RESET");
        rst = 1;
        wait_cycles(1);
        rst = 0;

        // =====================================================
        // TEST 1: FULL CYCLE - NO SENSORS
        // =====================================================
        $display("TEST 1: Full cycle, no sensors");

        // MAIN_GREEN (12)
        wait_cycles(12);

        // MAIN_YELLOW (2)
        wait_cycles(2);

        // SIDE_GREEN (6)
        wait_cycles(6);

        // SIDE_YELLOW (2)
        wait_cycles(2);

        // Back to MAIN_GREEN
        wait_cycles(2);

        // =====================================================
        // TEST 2: FULL CYCLE - WALK BUTTON
        // =====================================================
        $display("TEST 2: Full cycle with walk button");

        // MAIN_GREEN
        rst = 1;
        wait_cycles(1);
        rst = 0;
        wait_cycles(4);
        walk_button = 1;   // Press walk
        wait_cycles(1);
        walk_button = 0;

        // Finish MAIN_GREEN
        wait_cycles(8);

        // MAIN_YELLOW
        wait_cycles(2);

        // WALK state (3)
        wait_cycles(3);

        // SIDE_GREEN
        wait_cycles(6);

        // SIDE_YELLOW
        wait_cycles(2);

        // Back to MAIN_GREEN
        wait_cycles(2);

        // =====================================================
        // TEST 3: FULL CYCLE - VEHICLE SENSOR
        // =====================================================
        $display("TEST 3: Full cycle with vehicle sensor");

        // MAIN_GREEN
        rst = 1;
        wait_cycles(1);
        rst = 0;
        wait_cycles(3);
        traffic_sensor = 1; // Trigger early transition
        wait_cycles(6);

        // MAIN_YELLOW
        wait_cycles(2);

        // SIDE_GREEN
        wait_cycles(6);
        // Extend side green (taffic_sensor still 1)
        wait_cycles(3);
        traffic_sensor = 0;

        // SIDE_YELLOW
        wait_cycles(2);

        // Back to MAIN_GREEN
        wait_cycles(2);

        // ============================
        // END
        // ============================
        $display("Simulation complete");
        $stop;
    end

endmodule
