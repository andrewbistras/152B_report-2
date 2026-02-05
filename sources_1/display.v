
module display (
    input clk,
    
    input main_red,
    input main_yellow,
    input main_green,
    input side_red,
    input side_yellow,
    input side_green,
    input walk_reg,

    input [4:0] timer,

    output reg [3:0] anode,  // Selects which digit is ON (Active Low)
    output reg [6:0] seg,    // The LED pattern (Active Low)
    output wire dp
);

    wire [3:0] tens, ones; 
    assign tens = timer / 10;
    assign ones = timer % 10;

    initial begin
        anode = 4'b1110;
    end

    // shift cycle through the anodes
    always @(posedge clk) begin
        anode <= {anode[2:0], anode[3]};
    end
    
    assign dp = ~walk_reg;

    always @(*) begin
        case (anode)
            4'b1110: seg = map_digit(ones);
            4'b1101: seg = map_digit(tens);
            4'b1011: seg = {~side_yellow, 2'b11, ~side_green, 2'b11, ~side_red};
            4'b0111: seg = {~main_yellow, 2'b11, ~main_green, 2'b11, ~main_red};
            default: seg = 7'b1111111;
        endcase
    end

    function [6:0] map_digit (input [3:0] digit);
        case (digit)
            4'h0: map_digit = 7'b1000000; // 0
            4'h1: map_digit = 7'b1111001; // 1
            4'h2: map_digit = 7'b0100100; // 2
            4'h3: map_digit = 7'b0110000; // 3
            4'h4: map_digit = 7'b0011001; // 4
            4'h5: map_digit = 7'b0010010; // 5
            4'h6: map_digit = 7'b0000010; // 6
            4'h7: map_digit = 7'b1111000; // 7
            4'h8: map_digit = 7'b0000000; // 8
            4'h9: map_digit = 7'b0010000; // 9
            default: map_digit = 7'b1000000; // 0
        endcase
    endfunction
    
endmodule
