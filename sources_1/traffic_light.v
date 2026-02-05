
module traffic_light(
    input clk,
    input rst,
    input clk_en,
    input walk_button,
    input traffic_sensor,
    
    output main_red,
    output main_yellow,
    output main_green,
    
    output side_red,
    output side_yellow,
    output side_green,
    
    output reg walk_reg,
    output reg [4:0] timer
);
    
    reg [2:0] state;
        
    parameter MAIN_GREEN = 3'd0, MAIN_YELLOW = 3'd1, SIDE_GREEN = 3'd2, SIDE_YELLOW = 3'd3, WALK = 3'd4;

    assign main_green  = (state == MAIN_GREEN);
    assign main_yellow = (state == MAIN_YELLOW);
    assign main_red    = (state == SIDE_GREEN) || (state == SIDE_YELLOW) || (state == WALK);
    assign side_green  = (state == SIDE_GREEN);
    assign side_yellow = (state == SIDE_YELLOW);
    assign side_red    = (state == MAIN_GREEN) || (state == MAIN_YELLOW) || (state == WALK);
    // assign walk_light  = (state == WALK);  not particularly necessary

    initial begin
        state = MAIN_GREEN;
        timer = 0;
        walk_reg = 0;
    end
    
    always @(posedge clk or posedge rst) begin
        
        if (rst) begin
            
            state <= MAIN_GREEN;
            timer <= 0;
            walk_reg <= 0;
        
        end else begin
            if (walk_button && ~walk_reg)
                walk_reg <= 1;
            
            if (clk_en) begin
                timer <= timer + 1;
                
                case(state)
                    
                    MAIN_GREEN: begin
                        if ((timer == 7 && traffic_sensor) || timer == 11) begin
                            state <= MAIN_YELLOW;
                            timer <= 0;
                        end
                    end

                    MAIN_YELLOW: begin
                        if (timer == 1) begin
                            state <= walk_reg ? WALK : SIDE_GREEN;
                            timer <= 0;
                        end
                    end

                    SIDE_GREEN: begin
                        if ((timer == 5 && ~traffic_sensor) || timer == 8) begin
                            state <= SIDE_YELLOW;
                            timer <= 0;
                        end                    
                    end

                    SIDE_YELLOW: begin
                        if(timer == 1) begin
                            state <= MAIN_GREEN;
                            timer <= 0;
                        end
                    end
                    
                    WALK: begin
                        if (timer == 2) begin
                            state <= SIDE_GREEN;
                            timer <= 0;
                            walk_reg <= 0;
                        end
                    end
                    
                endcase

            end
        end
    end
endmodule
