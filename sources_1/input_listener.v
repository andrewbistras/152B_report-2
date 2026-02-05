
module input_listener (
    input clk,
    input reset,
    input valid_time,    // minimum time between two separate events are recognized
    input btn_in,        // raw bouncy button signal
    output reg output_event  // debounced "signal"; reg=l for one clk cycle per button press
);

    // stabilize button input
    reg raw_btn_state, stable_btn_state;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            raw_btn_state <= 0;
            stable_btn_state <= 0;
        end else begin
            raw_btn_state <= btn_in;
            stable_btn_state <= raw_btn_state;
        end
    end
    
    // debounce button input
    reg [1:0] valid_state_history = 2'b00;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            valid_state_history <= 0;
            output_event <= 0;
        end else if (valid_time) begin
            if (valid_state_history == 2'b00 & stable_btn_state == 1'b1) 
                output_event <= 1'b1;
            valid_state_history <= {valid_state_history[0], stable_btn_state};
        end else
            output_event <= 0;
    end
    
endmodule
