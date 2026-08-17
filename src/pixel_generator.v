`include "graphics_primitives.vh"

module pixel_generator(
    input wire clk,
    input wire frame_tick,
    input wire border,
    input wire [9:0] x,
    input wire [9:0] y,
    output reg [7:0] blue,
    output reg [7:0] green,
    output reg [7:0] red
);

reg [9:0] square_x = 10'd150;
reg [9:0] square_y = 10'd150;
reg [1:0] color_toggle = 0;

localparam RED = 0 ;
localparam BLUE = 1 ;
localparam GREEN = 2;
localparam YELLOW = 3 ;

always @(*) begin
    red   = 8'h00;
    green = 8'h00;
    blue  = 8'h00;

    if (!border) begin
        if(square(x , y , square_x , 150 , 80))
        begin
            case (color_toggle)
                RED : begin
                    red <= 8'hFF;
                    blue <= 8'h0;
                    green <= 8'h0;        
                end
                BLUE : begin
                    red <= 8'h0;
                    blue <= 8'hFF;
                    green <= 8'h0;        
                end
                GREEN : begin
                    red <= 8'h0;
                    blue <= 8'h0;
                    green <= 8'hFF;        
                end
                YELLOW : begin
                    red <= 8'hFF;
                    blue <= 8'h0;
                    green <= 8'hFF;        
                end
                default: color_toggle <= RED;
            endcase
        end
        if(circle(x , y , 150 , 150 , 450)) red <= 8'hFF;
    end
end

always @(posedge clk ) begin
    if(frame_tick) begin
        square_x <= square_x + 10'd10;
        if(square_x > 10'd639) begin
            square_x <= 0;
            color_toggle <= color_toggle + 2'd1;
        end


    end
end
endmodule